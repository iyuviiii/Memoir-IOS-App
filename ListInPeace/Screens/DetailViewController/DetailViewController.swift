//
//  DetailViewController.swift
//  ListInPeace
//
//  Created by Yuvraj Singh on 17/04/26.
//

import UIKit
import FirebaseFirestore
import FirebaseCore
import SDWebImage


class DetailViewController: UIViewController {

    var thought: Thought?
    let backgroundImageView = UIImageView()
    var isEditingMode = false
    
    
    
    @IBOutlet weak var ImageCardContainer: UIView!
    @IBOutlet weak var SavedImage: UIImageView!
    @IBOutlet weak var CategoryContainer: UIView!
    @IBOutlet weak var CategoryVIew: UIView!
    @IBOutlet weak var Categorylabel: UILabel!
    @IBOutlet weak var MemoTextCard: UIView!
    @IBOutlet weak var MemoryText: UITextView!
    @IBOutlet weak var TimeStampLabel: UILabel!
    @IBOutlet weak var Imageheight: NSLayoutConstraint!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let titleLabel = UILabel()
        titleLabel.text = "Saved Memory"
        titleLabel.font = UIFont(name: "Palatino-Bold", size: 30)
        titleLabel.textColor = .label
        
        navigationItem.titleView = titleLabel
        
        setupBackground()
        setupUI()
        fillData()
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Edit",style: .plain,target: self,action: #selector(editTapped))
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    
        NotificationCenter.default.addObserver(self,selector: #selector(keyboardWillShow),name: UIResponder.keyboardWillShowNotification, object: nil)

        NotificationCenter.default.addObserver(self,selector: #selector(keyboardWillHide),name: UIResponder.keyboardWillHideNotification,object: nil)
        
        
    }
    
    
    @objc func keyboardWillShow(_ notification: Notification) {
        
        Imageheight.constant = 0
        
        
        UIView.animate(withDuration: 0.25) {
            self.view.layoutIfNeeded()
        }
    }

    @objc func keyboardWillHide(_ notification: Notification) {
        
        Imageheight.constant = 200
        
        
        UIView.animate(withDuration: 0.25) {
            self.view.layoutIfNeeded()
        }
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    
    @objc func editTapped() {
        
        isEditingMode.toggle()
        
        if isEditingMode {
      
            MemoryText.isEditable = true
            MemoryText.becomeFirstResponder()
            
            navigationItem.rightBarButtonItem?.title = "Save"
            
           MemoryText.layer.borderWidth = 1.5
            
        } else {
        
            MemoryText.isEditable = false
            MemoryText.resignFirstResponder()
            
            navigationItem.rightBarButtonItem?.title = "Edit"
            
       
            MemoryText.layer.borderWidth = 0
            
            saveUpdatedThought()
        }
    }
    func setupBackground() {
            
            backgroundImageView.image = UIImage(named: "Smog")
            
            view.insertSubview(backgroundImageView, at: 0)
            
            backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
            
            NSLayoutConstraint.activate([
                backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
                backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
            ])
            
            backgroundImageView.contentMode = .scaleAspectFill
            backgroundImageView.clipsToBounds = true
            
            // overlaying for readability
            let overlay = UIView()
            overlay.backgroundColor = UIColor.black.withAlphaComponent(0.3)
            overlay.translatesAutoresizingMaskIntoConstraints = false
            
            backgroundImageView.addSubview(overlay)
            
            NSLayoutConstraint.activate([
                overlay.topAnchor.constraint(equalTo: backgroundImageView.topAnchor),
                overlay.bottomAnchor.constraint(equalTo: backgroundImageView.bottomAnchor),
                overlay.leadingAnchor.constraint(equalTo: backgroundImageView.leadingAnchor),
                overlay.trailingAnchor.constraint(equalTo: backgroundImageView.trailingAnchor)
            ])
        }

        // MARK: - UI SETUP
    func setupUI() {
        
        // Top Image
        SavedImage.contentMode = .scaleAspectFill
        SavedImage.clipsToBounds = true
        SavedImage.layer.cornerRadius = 15
        
        // Category badge
        // inner badge styling
        CategoryVIew.backgroundColor = UIColor.systemTeal.withAlphaComponent(0.5)
        CategoryVIew.layer.cornerRadius = 15
        CategoryVIew.clipsToBounds = true
        
        // border
        CategoryVIew.layer.borderWidth = 1
        CategoryVIew.layer.borderColor = UIColor.systemTeal.withAlphaComponent(0.6).cgColor
        
        // Blur Card (thinMaterial)
        MemoTextCard.backgroundColor = .clear
        MemoTextCard.layer.cornerRadius = 20
        MemoTextCard.clipsToBounds = false
        
        let blur = UIBlurEffect(style: .systemThinMaterial)
        let blurView = UIVisualEffectView(effect: blur)
        blurView.translatesAutoresizingMaskIntoConstraints = false
        blurView.layer.cornerRadius = 20
        blurView.clipsToBounds = true
        
        MemoTextCard.insertSubview(blurView, at: 0)
        
        NSLayoutConstraint.activate([
            blurView.topAnchor.constraint(equalTo: MemoTextCard.topAnchor),
            blurView.bottomAnchor.constraint(equalTo: MemoTextCard.bottomAnchor),
            blurView.leadingAnchor.constraint(equalTo: MemoTextCard.leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: MemoTextCard.trailingAnchor)
        ])
        
        // shadow
        MemoTextCard.layer.shadowColor = UIColor.black.cgColor
        MemoTextCard.layer.shadowOpacity = 0.25
        MemoTextCard.layer.shadowRadius = 12
        MemoTextCard.layer.shadowOffset = CGSize(width: 0, height: 6)
        
        // TextView
        MemoryText.isEditable = false
        MemoryText.isScrollEnabled = false
        MemoryText.layer.borderWidth = 0
        MemoryText.layer.borderColor = UIColor.black.cgColor
        MemoryText.layer.cornerRadius = 10
        MemoryText.backgroundColor = .clear
        MemoryText.font = UIFont(name: "Palatino", size: 26) ?? UIFont.systemFont(ofSize: 26)
        MemoryText.textContainerInset = UIEdgeInsets(top: 16, left: 12, bottom: 16, right: 12)
        MemoryText.textContainer.lineFragmentPadding = 0
        MemoryText.keyboardDismissMode = .interactive
       
        // Timestamp style
        TimeStampLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        TimeStampLabel.textColor = .white
        TimeStampLabel.textAlignment = .center
        TimeStampLabel.font = UIFont(name: "Palatino", size: 26) ?? UIFont.systemFont(ofSize: 26)
        TimeStampLabel.layer.cornerRadius = 10
        TimeStampLabel.clipsToBounds = true
        
     
        
    }

        // MARK: - DATA
        func fillData() {
            
            guard let thought = thought else { return }
            
            MemoryText.text = thought.title
            Categorylabel.text = "  🏷️ \(thought.category)  "
            
            let date = thought.date.dateValue()
            
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            
            // Emoji timestamp
            TimeStampLabel.text = "🕒 \(formatter.string(from: date))"
            
            // Image
            if let imageUrl = thought.imageUrl,
               !imageUrl.isEmpty,
               let url = URL(string: imageUrl) {
                
                SavedImage.sd_setImage(
                    with: url,
                    placeholderImage: UIImage(named: "Edit")
                )
                
            } else {
                SavedImage.image = UIImage(named: "noImage")
            }
        }

    func saveUpdatedThought() {
        
        guard let thought = thought else { return }
        
        let updatedText = MemoryText.text ?? ""
        
        Firestore.firestore()
            .collection("thoughts")
            .document(thought.id)
            .updateData([
                "title": updatedText
            ])
        
        print("Updated successfully")
    }
}
