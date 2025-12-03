//
//  EvaluateViewController.swift
//  Hand
//
//  Created by 陈爽 on 2025/4/21.
//

import UIKit

class EvaluateViewController:UIViewController{
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNav()
        setupUI()
    }
    
    private func setupNav() {
        self.navigationController?.navigationBar.isHidden = false
        navigationController?.navigationBar.titleTextAttributes =
        [
            .foregroundColor: UIColor.black,
            .font : UIFont.boldSystemFont(ofSize: 18)//加粗
        ]
        navigationItem.title = "Evaluation"
    }
    
    private func setupUI(){
        self.view.addSubview(backView)
        backView.addSubview(effectView)
        backView.frame = self.view.frame
        effectView.frame = backView.frame
        
        self.view.addSubview(centerImage)
        centerImage.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            centerImage.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant:16),
            centerImage.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant:-16),
            
            centerImage.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant: 16),
            centerImage.heightAnchor.constraint(equalToConstant: 342)
        ])
        
        self.view.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: self.centerImage.bottomAnchor, constant: 50),
            titleLabel.widthAnchor.constraint(equalToConstant: 235),
            titleLabel.heightAnchor.constraint(equalToConstant: 52)
        ])
        
        self.view.addSubview(subtitleLabel)
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            subtitleLabel.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 17),
            subtitleLabel.widthAnchor.constraint(equalToConstant: 348),
            subtitleLabel.heightAnchor.constraint(equalToConstant: 48)
        ])
        
        self.view.addSubview(tryBtn)
        tryBtn.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            tryBtn.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            tryBtn.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 37),
            tryBtn.widthAnchor.constraint(equalToConstant: 291),
            tryBtn.heightAnchor.constraint(equalToConstant: 45)
        ])
    }
    
    lazy var backView:UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "backNew")
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()
    
    lazy var effectView: UIVisualEffectView = {
        let effect = UIBlurEffect(style: UIBlurEffect.Style.light)//模糊效果
        let effectView = UIVisualEffectView(effect: effect)
        return effectView
    }()
    
    lazy var centerImage:UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(named: "tryImage")
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    
    lazy var titleLabel:UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.textColor = .black
        label.text = "手部健康小测评"
        label.font = UIFont.boldSystemFont(ofSize: 24)
        return label
    }()
    
    lazy var subtitleLabel:UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.textColor = .secondaryText
        label.text = "只需回答几个简单问题\n我们将为您定制适合当前状况的手部训练方案。"
        label.numberOfLines = 0 // 设置为 0 以支持多行显示
        label.font = UIFont.boldSystemFont(ofSize: 16)
        return label
    }()
    
    lazy var tryBtn:UIButton = {
        let button = UIButton()
        button.setTitle("开 始", for: .normal)
        button.titleLabel?.textColor = .white
        button.titleLabel?.textAlignment = .center
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18)
        button.backgroundColor = .orange
        button.addTarget(self, action: #selector(clickTryBtn), for: .touchUpInside)
        button.layer.cornerRadius = 8
        return button
    }()
    
    @objc func clickTryBtn(){
        let view = DetailEvaluateViewController()
        self.navigationController?.pushViewController(view, animated: true)
    }
    
}
