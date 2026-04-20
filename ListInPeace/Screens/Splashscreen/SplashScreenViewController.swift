//
//  SplashScreenViewController.swift
//  ListInPeace
//
//  Created by Yuvraj Singh on 11/11/25.
//

import UIKit

class SplashScreenViewController: UIViewController {
    
    @IBOutlet weak var NameLabel: UILabel!
    @IBOutlet weak var LogoImage: UIImageView!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        NameLabel.alpha = 0
        NameLabel.transform = CGAffineTransform(translationX: 0, y: 20)
       
        // Start with transparent & smaller logo
        LogoImage.alpha = 0.0
        LogoImage.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        NameLabel.text = "Memoir"
        NameLabel.textColor = .label
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        animateLogo()
    }
    
    private func animateLogo() {
        
        // Step 1: Logo fade-in
        UIView.animate(withDuration: 1.0,
                       delay: 0.0,
                       options: .curveEaseOut,
                       animations: {
            self.LogoImage.alpha = 1.0
            self.LogoImage.transform = .identity
        }, completion: { _ in
            
            // Step 2: Label animate (AFTER logo)
            UIView.animate(withDuration: 0.6,
                           delay: 0.2,
                           options: .curveEaseOut,
                           animations: {
                self.NameLabel.alpha = 1
                self.NameLabel.transform = .identity
            }, completion: { _ in
                
                // Step 3: Wait then fade out both
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    
                    UIView.animate(withDuration: 0.8,
                                   delay: 0.0,
                                   options: .curveEaseInOut,
                                   animations: {
                        
                        self.LogoImage.alpha = 0
                        self.NameLabel.alpha = 0
                        
                        self.LogoImage.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
                        
                    }, completion: { _ in
                        self.showMainScreen()
                    })
                }
            })
        })
    }
    
    private func showMainScreen() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let sceneDelegate = windowScene.delegate as? SceneDelegate,
              let window = sceneDelegate.window else { return }
        
        // Replace this with ThoughtScreen class & xib name
        let thoughtVC = ThoughtScreenViewController(nibName: "ThoughtScreenViewController", bundle: nil)
        
        // Optional: Add a navigation controller if needed
        let navVC = UINavigationController(rootViewController: thoughtVC)
        navVC.modalTransitionStyle = .crossDissolve
        navVC.modalPresentationStyle = .fullScreen
        
        //Smooth fade transition
        UIView.transition(with: window,duration: 0.5,options: .transitionCrossDissolve,animations: {
            window.rootViewController = navVC
        }, completion: nil)
    }
}
