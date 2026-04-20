//
//  ThoughtCell.swift
//  ListInPeace
//
//  Created by Yuvraj Singh on 11/12/25.
//

import UIKit
import FirebaseCore
import SDWebImage

class ThoughtCell: UITableViewCell {
    
    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM dd, yyyy - hh:mm a"
        return f
    }()
    
    @IBOutlet weak var MemoImage: UIImageView!
    @IBOutlet weak var CellView: UIView!
    @IBOutlet weak var TitleLbl: UILabel!
    @IBOutlet weak var TagLbl: UILabel!
    @IBOutlet weak var DateLbl: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
      SetupUI()
   
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        
        MemoImage.image = UIImage(systemName: "photo")
        MemoImage.sd_cancelCurrentImageLoad() // ✅ important
    }

    
    func SetupUI() {
       
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        
        // BLUR (ONLY ONCE)
        let blur = UIBlurEffect(style: .systemUltraThinMaterialDark)
        let blurView = UIVisualEffectView(effect: blur)
        blurView.frame = CellView.bounds
        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        blurView.layer.cornerRadius = 18
        blurView.clipsToBounds = true
        CellView.insertSubview(blurView, at: 0)
        
        // BORDER + SHADOW
        CellView.layer.cornerRadius = 18
        CellView.layer.borderWidth = 0.8
        CellView.layer.borderColor = UIColor.white.withAlphaComponent(0.25).cgColor
        
        CellView.layer.shadowColor = UIColor.black.cgColor
        CellView.layer.shadowOpacity = 0.08
        CellView.layer.shadowRadius = 10
        CellView.layer.shadowOffset = CGSize(width: 0, height: 4)
        
        // TEXT
        TitleLbl.numberOfLines = 2
        TitleLbl.textColor = .label
        TitleLbl.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        
        TagLbl.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        TagLbl.textColor = .systemTeal
        
        DateLbl.font = UIFont.systemFont(ofSize: 12)
        DateLbl.textColor = .secondaryLabel
        
        // IMAGE
        MemoImage.layer.shadowColor = UIColor.black.cgColor
        MemoImage.layer.shadowOpacity = 1
        MemoImage.layer.shadowRadius = 10
        MemoImage.layer.cornerRadius = 12
        MemoImage.clipsToBounds = true
        MemoImage.backgroundColor = .systemGray6
        MemoImage.contentMode = .scaleAspectFill

    }
    func configure(with thought: Thought, isSelected: Bool = false) {
        
        TitleLbl.text = thought.title
        TagLbl.text = thought.category
        
        TagLbl.backgroundColor = UIColor.gray.withAlphaComponent(0.2)
        TagLbl.layer.cornerRadius = 6
        TagLbl.clipsToBounds = true
        TagLbl.textAlignment = .center
        
        // DATE
        let date = thought.date.dateValue()
        DateLbl.text = ThoughtCell.dateFormatter.string(from: date)
        
        // SDWebImage 
        if let urlString = thought.imageUrl,
           let url = URL(string: urlString),
           !urlString.isEmpty {
            
            MemoImage.sd_setImage(
                with: url,
                placeholderImage: UIImage(systemName: "photo"),
                options: [.continueInBackground, .retryFailed]
            )
            
        } else {
            MemoImage.image = UIImage(systemName: "photo")
            MemoImage.tintColor = .systemGray3
            MemoImage.contentMode = .scaleAspectFit
        }
        
        // SELECTED STATE
        if isSelected {
            CellView.layer.borderColor = UIColor.systemBlue.withAlphaComponent(0.4).cgColor
            CellView.layer.shadowOpacity = 0.35
        } else {
            CellView.layer.borderColor = UIColor.white.withAlphaComponent(0.25).cgColor
            CellView.layer.shadowOpacity = 0.15
        }
    }
}
