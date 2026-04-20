//
//  AddScreenViewController.swift
//  ListInPeace
//
//  Created by Yuvraj Singh on 10/04/26.
//

import UIKit
import FirebaseStorage
import FirebaseFirestore

class AddScreenViewController: UIViewController {
    
    let db = Firestore.firestore()
    let storage = Storage.storage()
    let placeholderLabel = UILabel()
    var selectedCategory: String = "General"
    let defaultCategories = ["General", "Work", "Ideas", "Personal"]
    var selectedImage: UIImage?
    
    @IBOutlet weak var CatBtn: UIButton!
    @IBOutlet weak var ImageHeight: NSLayoutConstraint!
    @IBOutlet weak var ImageContainer: UIView!
    @IBOutlet weak var CategoryContainerView: UIView!
    @IBOutlet weak var TextcontainerView: UIView!
    @IBOutlet weak var MemoImage: UIImageView!
    @IBOutlet weak var CamButton: UIButton!
    @IBOutlet weak var IdeaTextView: UITextView!
    @IBOutlet weak var ButtonBlur: UIVisualEffectView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupPlaceholder()
        setupBlur()
        setupCategoryMenu() 
        setupBackground()
        applyGlassEffect(to: ImageContainer)
        applyGlassEffect(to: CategoryContainerView)
        applyGlassEffect(to: TextcontainerView)
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tap)
        CatBtn.setTitle(" \(selectedCategory) ⌄", for: .normal)
       
        let titleLabel = UILabel()
        titleLabel.text = "New Memory"
        titleLabel.font = UIFont(name: "Palatino-Bold", size: 30)
        titleLabel.textColor = .label

        navigationItem.titleView = titleLabel
        
        let saveBtn = UIBarButtonItem(title: "Save",style: .done,target: self,action: #selector(saveTapped))
        navigationItem.rightBarButtonItem = saveBtn
        
        NotificationCenter.default.addObserver(self,selector: #selector(keyboardWillShow),name: UIResponder.keyboardWillShowNotification,object: nil)
        NotificationCenter.default.addObserver(self,selector: #selector(keyboardWillHide),name: UIResponder.keyboardWillHideNotification,object: nil)
        
    }
    
    
    @objc func keyboardWillShow(_ notification: Notification) {
        
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        
        let keyboardHeight = keyboardFrame.height
        
        IdeaTextView.contentInset.bottom = keyboardHeight
        IdeaTextView.verticalScrollIndicatorInsets.bottom = keyboardHeight
        
        ImageContainer.isHidden = true
        
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }
   
    @objc func keyboardWillHide(_ notification: Notification) {
        
        IdeaTextView.contentInset.bottom = 0
        IdeaTextView.verticalScrollIndicatorInsets.bottom = 0
        
        ImageContainer.isHidden = false
        
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }
    
    @objc func saveTapped() {
        saveThought()
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        ButtonBlur.layer.cornerRadius = ButtonBlur.frame.height / 2
        ButtonBlur.clipsToBounds = true
    }
    
    @IBAction func CameraButton(_ sender: UIButton) {
        showImagePickerOptions()
        
    }
    
//    MARK: - Cloudninary Code
    
    func uploadImageToCloudinary(image: UIImage, completion: @escaping (String?) -> Void) {
        
        guard let data = image.jpegData(compressionQuality: 0.7) else {
            completion(nil)
            return
        }
        
        let url = URL(string: "https://api.cloudinary.com/v1_1/djcnf3mgb/image/upload")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // preset
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"upload_preset\"\r\n\r\n".data(using: .utf8)!)
        body.append("memo_upload\r\n".data(using: .utf8)!)
        
        // image
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(data)
        body.append("\r\n".data(using: .utf8)!)
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            
            if let error = error {
                print("Upload error:", error)
                completion(nil)
                return
            }
            
            guard let data = data else {
                completion(nil)
                return
            }
            
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let url = json["secure_url"] as? String {
                
                print("Upload success:", url)
                completion(url)
            } else {
                print("Upload failed")
                completion(nil)
            }
            
        }.resume()
    }
//    MARK: - Thoughts
    
    
    func saveThought() {
        
        guard let text = IdeaTextView.text, !text.isEmpty else {
            showAlert(message: "Please write something")
            return
        }
        
        let category = selectedCategory
        
        if let image = selectedImage {
            
            print("Selected Image:", true)
            
            uploadImageToCloudinary(image: image) { [weak self] url in
                guard let self = self else { return }
                
                print("URL received:", url ?? "nil")
                
                let thought = Thought(
                    title: text,
                    category: category,
                    imageUrl: url
                )
                
                self.db.collection("thoughts")
                    .document(thought.id)
                    .setData(thought.toDict)
                
                print("Firestore saved")
                
                DispatchQueue.main.async {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        
        } else {
            print("No Image Selected")
            let thought = Thought(
                title: text,
                category: category
            )
            
            db.collection("thoughts")
                .document(thought.id)
                .setData(thought.toDict)
            
            navigationController?.popViewController(animated: true)
        }
    }
    
    
    
    func showAddCategoryAlert() {
        
        let alert = UIAlertController(title: "New Category", message: nil, preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "Enter category"
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        alert.addAction(UIAlertAction(title: "Save", style: .default, handler: { _ in
            
            if let text = alert.textFields?.first?.text, !text.isEmpty {
                self.selectedCategory = text
                self.CatBtn.setTitle(" \(text) ⌄", for: .normal)
            }
        }))
        
        present(alert, animated: true)
    }
   
    func showUpgradeAlert() {
        
        let alert = UIAlertController(
            title: "Pro Feature 🔒",
            message: "Create your own categories with Pro",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Upgrade", style: .default, handler: { _ in
            // navigate to subscription screen
        }))
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
    func handleCustomCategory() {
        
        let isPremium = false 
        
        if isPremium {
            showAddCategoryAlert()
        } else {
            showUpgradeAlert()
        }
    }
    
    @IBAction func Categorytapped(_ sender: UIButton) {
        let alert = UIAlertController(title: "Select Category", message: nil, preferredStyle: .actionSheet)
        
        // Default categories
        for cat in defaultCategories {
            alert.addAction(UIAlertAction(title: cat, style: .default, handler: { _ in
                self.selectedCategory = cat
                self.CatBtn.setTitle(" \(cat) ⌄", for: .normal)
            }))
        }
        
        // Custom category option
        alert.addAction(UIAlertAction(title: "➕ Add Custom", style: .default, handler: { _ in
            self.handleCustomCategory()
        }))
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
        
    }
    
    
}

extension AddScreenViewController: UITextViewDelegate {
    
    func textViewDidChange(_ IdeaTextView: UITextView) {
        placeholderLabel.isHidden = !IdeaTextView.text.isEmpty
    }
}

//MARK: - Setups

extension AddScreenViewController {
    
    func setupUI() {
        
        // Image default
        MemoImage.image = UIImage(systemName: "photo")
        MemoImage.tintColor = .systemGray3
        MemoImage.contentMode = .scaleAspectFit
        MemoImage.backgroundColor = .clear
        MemoImage.layer.cornerRadius = 10
        MemoImage.clipsToBounds = true
        
        // Container
        CategoryContainerView.backgroundColor = .clear
        CategoryContainerView.layer.cornerRadius = 15
        CategoryContainerView.layer.borderWidth = 1
        CategoryContainerView.layer.borderColor = UIColor.lightGray.cgColor
        
        TextcontainerView.backgroundColor = .clear
        TextcontainerView.layer.borderColor = UIColor.lightGray.cgColor
        TextcontainerView.layer.cornerRadius = 15
        TextcontainerView.layer.borderWidth = 1
      
        ImageContainer.backgroundColor = .clear
        ImageContainer.layer.borderColor = UIColor.lightGray.cgColor
        ImageContainer.layer.borderWidth = 1.0
        ImageContainer.layer.cornerRadius = 10
        
        ImageContainer.layer.shadowColor = UIColor.black.cgColor
        ImageContainer.layer.shadowOpacity = 0.2
        ImageContainer.layer.shadowOffset = CGSize(width: 0, height: 3)
        ImageContainer.layer.shadowRadius = 4
        ImageContainer.clipsToBounds = false
        
        // TextView
        IdeaTextView.backgroundColor = .clear
        IdeaTextView.layer.borderWidth = 1.0
        IdeaTextView.layer.borderColor = UIColor.lightGray.cgColor
        IdeaTextView.layer.cornerRadius = 15
        IdeaTextView.delegate = self
        
        // Button
        CamButton.backgroundColor = .clear
        CamButton.tintColor = .white
    }
    
    func setupPlaceholder() {
        placeholderLabel.text = "Write your thought..."
        placeholderLabel.textColor = .secondaryLabel
        placeholderLabel.font = UIFont.systemFont(ofSize: 25)
        
        IdeaTextView.addSubview(placeholderLabel)
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            placeholderLabel.topAnchor.constraint(equalTo: IdeaTextView.topAnchor, constant: 8),
            placeholderLabel.leadingAnchor.constraint(equalTo: IdeaTextView.leadingAnchor, constant: 8)
        ])
        
        placeholderLabel.isHidden = !IdeaTextView.text.isEmpty
    }
    
    func setupBlur() {
        ButtonBlur.effect = UIBlurEffect(style: .systemThinMaterialLight)
        
        ButtonBlur.backgroundColor = UIColor.systemTeal.withAlphaComponent(1)
        
        // Inner border (glass edge)
        ButtonBlur.layer.borderWidth = 0.6
        ButtonBlur.layer.borderColor = UIColor.white.withAlphaComponent(1).cgColor
        
        // Outer glow (concentric feel)
        ButtonBlur.layer.shadowColor = UIColor.systemBlue.cgColor
        ButtonBlur.layer.shadowOpacity = 0.6
        ButtonBlur.layer.shadowRadius = 10
        ButtonBlur.layer.shadowOffset = .zero
    }
    
    func setupBackground() {
        let bgImageView = UIImageView(frame: view.bounds)
        bgImageView.image = UIImage(named: "Subs") // apna image naam
        bgImageView.contentMode = .scaleAspectFill
        bgImageView.translatesAutoresizingMaskIntoConstraints = false
        
        view.insertSubview(bgImageView, at: 0) // sabse peeche daal diya
        
        NSLayoutConstraint.activate([
            bgImageView.topAnchor.constraint(equalTo: view.topAnchor),
            bgImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            bgImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bgImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }
    
    func setupCategoryMenu() {
        
        var actions: [UIAction] = []
        
        for cat in defaultCategories {
            let action = UIAction(title: cat) { _ in
                self.selectedCategory = cat
                self.CatBtn.setTitle(" \(cat) ⌄", for: .normal)
            }
            actions.append(action)
        }
        
        // Custom category
        let custom = UIAction(title: "➕ Add Custom") { _ in
            self.handleCustomCategory()
        }
        
        actions.append(custom)
        
        CatBtn.menu = UIMenu(title: "Select Category", children: actions)
        CatBtn.showsMenuAsPrimaryAction = true
    }
    func showImagePickerOptions() {
        let alert = UIAlertController(title: "Add Photo", message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Take Photo", style: .default, handler: { _ in
            self.openCamera()
        }))
        
        alert.addAction(UIAlertAction(title: "Choose from Gallery", style: .default, handler: { _ in
            self.openGallery()
        }))
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
    
    func applyGlassEffect(to view: UIView) {
        
        // light blur
        let blur = UIBlurEffect(style: .systemUltraThinMaterial)
        let blurView = UIVisualEffectView(effect: blur)
        blurView.frame = view.bounds
        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        // thoda white tint (glass feel)
        view.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        
        // rounded corners maintain
        blurView.layer.cornerRadius = view.layer.cornerRadius
        blurView.clipsToBounds = true
        
        view.insertSubview(blurView, at: 0)
        
        // border for glass edge
        view.layer.borderWidth = 0.5
        view.layer.borderColor = UIColor.white.withAlphaComponent(0.25).cgColor
    }
}

//MARK: - Open Camera and gallery
extension AddScreenViewController {
    
    func openCamera() {
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            let picker = UIImagePickerController()
            picker.sourceType = .camera
            picker.delegate = self
            present(picker, animated: true)
        } else {
            showAlert(message: "Camera not available")
        }
    }
    
    func openGallery() {
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = self
        present(picker, animated: true)
    }
}

// MARK: - Image Picker Delegate
extension AddScreenViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    func imagePickerController(_ picker: UIImagePickerController,
                               didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
       
        if let image = info[.originalImage] as? UIImage {
            self.selectedImage = image   // IMPORTANT
            MemoImage.image = image
            MemoImage.contentMode = .scaleAspectFill
        }
        
        dismiss(animated: true)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        dismiss(animated: true)
    }
}

// MARK: - Alert
extension AddScreenViewController {
    
    func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
