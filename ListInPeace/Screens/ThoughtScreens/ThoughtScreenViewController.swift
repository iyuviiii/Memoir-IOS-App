//
//  ThoughtScreenViewController.swift
//  ListInPeace
//
//  Created by Yuvraj Singh on 11/12/25.
//

import UIKit
import SwiftUI
import FirebaseFirestore

class ThoughtScreenViewController: UIViewController {
    
    let db = Firestore.firestore()
   
    var listener: ListenerRegistration?
    var selectedThoughtForDetail: Thought?
    var selectedIndex: IndexPath?
    var filteredThoughts: [Thought] = []
    var isSearching = false
    var thoughts: [Thought] = []
   
//MARK: -  Outlets
    
    
    @IBOutlet weak var LabeImg: UIImageView!
    @IBOutlet weak var MainView: UIView!
    @IBOutlet weak var ProBtn: UIButton!
    @IBOutlet weak var NameLbl: UILabel!
    @IBOutlet weak var ThoughtTbl: UITableView!
    @IBOutlet weak var SearchBar: UISearchBar!
    
    
//     MARK: - ViewDidload
   
    override func viewDidLoad() {
        super.viewDidLoad()
      
        
        print("Firebase DB:", db)
        
        ThoughtTbl.delegate = self
        ThoughtTbl.dataSource = self
        ThoughtTbl.register(UINib(nibName: "ThoughtCell", bundle: nil), forCellReuseIdentifier: "ThoughtCell")
        ThoughtTbl.separatorStyle = .singleLine
        SearchBar.delegate = self
        LabeImg.contentMode = .scaleAspectFill
        LabeImg.clipsToBounds = true
        ThoughtTbl.backgroundColor = .clear
        styleSearchBar()
        
        let titleLabel = UILabel()
        titleLabel.text = "Memoir"
        titleLabel.font = UIFont(name: "Palatino-Bold", size: 30)
        titleLabel.textColor = .label
        titleLabel.textAlignment = .center

        navigationItem.titleView = titleLabel
        
        let proButton = UIBarButtonItem(image: UIImage(systemName: "crown.fill"),style: .plain, target: self,action: #selector(proTapped))
        proButton.tintColor = .systemYellow
        navigationItem.rightBarButtonItem = proButton
       
        
        view.addSubview(floatingButton)
        floatingButton.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            floatingButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            floatingButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            floatingButton.widthAnchor.constraint(equalToConstant: 56),
            floatingButton.heightAnchor.constraint(equalToConstant: 56)
        ])
        
        floatingButton.addTarget(self, action: #selector(addNewThought), for: .touchUpInside)
        ThoughtTbl.contentInset = UIEdgeInsets(top:0, left:0, bottom: 130, right:0)
        ThoughtTbl.reloadData()
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        listener?.remove()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchThoughts()
    }
//    MARK: - all Functions
    
    func fetchThoughts() {
        
        listener?.remove()
        
        listener = db.collection("thoughts")
            .order(by: "date", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                
                guard let self = self else { return }
                
                if let error = error {
                    print("Firestore Error:", error)
                    return
                }
                
                guard let documents = snapshot?.documents else { return }

            
                self.thoughts = documents.compactMap {
                    Thought(document: $0)
                }

            
                if self.isSearching {
                    
                    let searchText = self.SearchBar.text?
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                        .lowercased() ?? ""
                    
                    self.filteredThoughts = self.thoughts.filter {
                        $0.category
                            .trimmingCharacters(in: .whitespacesAndNewlines)
                            .lowercased()
                            .hasPrefix(searchText)
                    }
                }
                DispatchQueue.main.async {
                    self.ThoughtTbl.reloadData()
                }
            }
    }
    
    func openDetail(thought: Thought) {
        
        let vc = DetailViewController(nibName: "DetailViewController", bundle: nil)
        vc.thought = thought
        
        navigationController?.pushViewController(vc, animated: true)
    }
    
    @objc func proTapped() {
        
        let subscriptionView = SubscriptionView()
        let hostingController = UIHostingController(rootView: subscriptionView)
        
        hostingController.modalPresentationStyle = .fullScreen
        hostingController.modalTransitionStyle = .coverVertical 
        
        present(hostingController, animated: true)
    }
    
        private let floatingButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "plus"), for: .normal)
        button.tintColor = .white
        button.backgroundColor = UIColor.systemTeal
        button.layer.cornerRadius = 28
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.3
        button.layer.shadowOffset = CGSize(width: 0, height: 3)
        button.layer.shadowRadius = 3
        return button
    }()
    
    func styleSearchBar() {
        SearchBar.searchTextField.backgroundColor = UIColor.systemGray5.withAlphaComponent(0.4)
        SearchBar.searchTextField.textColor = .label
        SearchBar.searchTextField.leftView?.tintColor = .secondaryLabel
        SearchBar.searchTextField.layer.cornerRadius = 16
        SearchBar.searchTextField.clipsToBounds = true
        SearchBar.searchTextField.layer.borderWidth = 0.5
        SearchBar.searchTextField.layer.borderColor = UIColor.secondaryLabel.cgColor
        SearchBar.backgroundImage = UIImage()
        SearchBar.searchBarStyle = .minimal
    }
    


        
    @objc private func addNewThought() {
        let vc = AddScreenViewController(nibName: "AddScreenViewController", bundle: nil)
        self.navigationController?.pushViewController(vc, animated: true)
        
        
    }
}

// MARK: - Delegate

extension ThoughtScreenViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 200
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 16
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        let footerView = UIView()
        footerView.backgroundColor = .clear
        return footerView
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        let thought = isSearching
            ? filteredThoughts[indexPath.section]
            : thoughts[indexPath.section]
    
        // Selection logic
        if selectedIndex == indexPath {
            selectedIndex = nil
        } else {
            selectedIndex = indexPath
        }
        
        tableView.reloadData()
        
        
        tableView.deselectRow(at: indexPath, animated: true)
        openDetail(thought: thought)
    }
  
//           Swipe Actions (Delete only)
   
    func tableView(_ tableView: UITableView,leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {

        let pinAction = UIContextualAction(style: .normal, title: "Pin") { _,_, completion in
            
            var thought = self.isSearching
                ? self.filteredThoughts[indexPath.section]
                : self.thoughts[indexPath.section]
            
            // Toggle pin state
            thought.isPinned.toggle()
            
            // Update Firestore
            self.db.collection("thoughts")
                .document(thought.id)
                .updateData(["isPinned": thought.isPinned])
            
            completion(true)
        }
        
        pinAction.image = UIImage(systemName: "pin.fill")
        pinAction.backgroundColor = .systemOrange
        
        return UISwipeActionsConfiguration(actions: [pinAction])
    }
    
    func tableView(_ tableView: UITableView,trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath ) -> UISwipeActionsConfiguration? {

        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { _,_, completion in

            let thought = self.isSearching
                ? self.filteredThoughts[indexPath.section] : self.thoughts[indexPath.section]

            self.db.collection("thoughts").document(thought.id).delete()

            completion(true)
        }

        deleteAction.image = UIImage(systemName: "trash")
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }

}

// MARK: - Datasource

extension ThoughtScreenViewController: UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return isSearching ? filteredThoughts.count : thoughts.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ThoughtCell", for: indexPath) as? ThoughtCell else {
            return UITableViewCell()
        }
        
        let thought = isSearching ? filteredThoughts[indexPath.section] : thoughts[indexPath.section]
        
   
        cell.configure(with: thought, isSelected: selectedIndex == indexPath)
        
        cell.selectionStyle = .none
        cell.backgroundColor = .clear
        cell.layer.cornerRadius = 16
        cell.layer.shadowOpacity = 0.18
        cell.layer.shadowRadius = 6
        cell.layer.shadowOffset = CGSize(width: 0, height: 3)
        cell.layer.shadowColor = UIColor.black.cgColor
        cell.clipsToBounds = false
        
        return cell
    }
}
// MARK: - SearchDelegate

extension ThoughtScreenViewController: UISearchBarDelegate {
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        
        let cleanText = searchText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
        
        if cleanText.isEmpty {
            isSearching = false
            filteredThoughts.removeAll()
        } else {
            isSearching = true
            
            filteredThoughts = thoughts.filter {
                $0.category
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .lowercased()
                    .hasPrefix(cleanText)
            }
        }
        
        ThoughtTbl.reloadData()
    }
    
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        
        UIView.animate(withDuration: 0.3) {
            self.view.endEditing(true)
        }
        
        let searchText = searchBar.text?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased() ?? ""
        
        if !searchText.isEmpty {
            isSearching = true
            
            filteredThoughts = thoughts.filter {
                $0.category
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .lowercased()
                    .hasPrefix(searchText)
            }
        } else {
            isSearching = false
            filteredThoughts.removeAll()
        }
        
        ThoughtTbl.reloadData()
    }
    
    
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        
        isSearching = false
        searchBar.text = ""
        filteredThoughts.removeAll()
        
        UIView.animate(withDuration: 0.3) {
            self.view.endEditing(true)
        }
        
        ThoughtTbl.reloadData()
    }
}
