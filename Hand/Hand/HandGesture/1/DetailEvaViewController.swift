//
//  DetailEvaluateViewController.swift
//  Hand
//
//  Created by 陈爽 on 2025/4/21.
//


import UIKit

class DetailEvaluateViewController:UIViewController{
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNav()
        setupUI()
        setupSlider()
    }
    
    private func setupNav() {
        self.navigationController?.navigationBar.isHidden = false
        navigationController?.navigationBar.titleTextAttributes =
        [
            .foregroundColor: UIColor.black,
            .font : UIFont.boldSystemFont(ofSize: 18)//加粗
        ]
        navigationItem.title = "疼痛评估"
    }
    
    private func setupUI(){
        self.view.addSubview(backView)
        backView.addSubview(effectView)
        backView.frame = self.view.frame
        effectView.frame = backView.frame
        
        self.view.addSubview(bottomImage)
        bottomImage.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            bottomImage.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor,constant: -8),
            bottomImage.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            bottomImage.widthAnchor.constraint(equalToConstant: 300),
            bottomImage.heightAnchor.constraint(equalToConstant: 245),
        ])
        
        self.view.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant: 12),
            titleLabel.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            titleLabel.heightAnchor.constraint(equalToConstant: 180)
        ])
        self.view.addSubview(slideView)
        slideView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            slideView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant:26),
            slideView.heightAnchor.constraint(equalToConstant: 100),
            slideView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: 16),
            slideView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -16),
        ])
        
        self.view.addSubview(nextBtn)
        nextBtn.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            nextBtn.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            nextBtn.topAnchor.constraint(equalTo: slideView.bottomAnchor, constant: 36),
            nextBtn.widthAnchor.constraint(equalToConstant: 291),
            nextBtn.heightAnchor.constraint(equalToConstant: 45)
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
    
    lazy var bottomImage:UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(named: "askImage")
        iv.contentMode = .scaleAspectFill
        return iv
    }()
    
    lazy var titleLabel:UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.numberOfLines = 0
        
        let titleText = "您在过去一周内\n手部的平均疼痛程度为？"
        let attributes:[NSAttributedString.Key:Any] = [
            .foregroundColor :UIColor.black,
            .font:UIFont.boldSystemFont(ofSize: 32),
        ]
        let titleAttributedText = NSAttributedString(string: titleText, attributes: attributes)
        
        let subtitleText = "\n\n(0 = 无痛，10 = 极度疼痛)"
        let subtitleAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.secondaryText,
            .font: UIFont.boldSystemFont(ofSize: 24)
        ]
        let subtitleAttributedText = NSAttributedString(string:subtitleText,attributes: subtitleAttributes)
        
        //创建可变的富文本字符串
        let combinedAttributedText = NSMutableAttributedString(attributedString:titleAttributedText)
        combinedAttributedText.append(subtitleAttributedText)
        
        label.attributedText = combinedAttributedText
        return label
    }()

    lazy var nextBtn:UIButton = {
        let button = UIButton()
        button.setTitle("下一步", for: .normal)
        button.titleLabel?.textColor = .white
        button.titleLabel?.textAlignment = .center
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18)
        button.backgroundColor = .orange
        button.addTarget(self, action: #selector(clickNextBtn), for: .touchUpInside)
        button.layer.cornerRadius = 8
        return button
    }()
    
    @objc func clickNextBtn(){
        let view = NormalEvaViewController(data: modeules,score:Int(self.painSlider.value))//debug
        self.navigationController?.pushViewController(view, animated: true)
    }
 
    lazy var slideView:UIView = {
        let view = UIView()
        view.layer.cornerRadius = 10
        view.backgroundColor = .blue
        return view
    }()
    
    lazy var painSlider:UISlider = {
        let slider = UISlider()
        slider.maximumValue = 10
        slider.minimumValue = 0
        slider.value = 5
        slider.addTarget(self, action: #selector(sliderValueChanged(_:)), for: .valueChanged)
        slider.minimumTrackTintColor = UIColor.systemGreen
        slider.maximumTrackTintColor = UIColor.systemGray
        slider.thumbTintColor = UIColor.orange
        return slider
    }()
    
    @objc func sliderValueChanged(_ sender: UISlider) {
        let currentValue = sender.value
        sender.thumbTintColor = currentValue > 5 ? UIColor.systemRed : UIColor.systemBlue
        print("当前疼痛值: \(currentValue)")
    }
    
    lazy var tickMarks:UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .equalSpacing
        return stack
    }()
    
    private func setupSlider(){
        for i in 0...10{
            let label = UILabel()
            label.text = "\(i)"
            label.font = UIFont.boldSystemFont(ofSize: 12)
            label.textColor = UIColor.darkGray
            tickMarks.addArrangedSubview(label)
        }
        slideView.addSubview(painSlider)
        slideView.addSubview(tickMarks)
        
        painSlider.translatesAutoresizingMaskIntoConstraints = false
        tickMarks.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            painSlider.centerYAnchor.constraint(equalTo: slideView.centerYAnchor,constant: -8),
            painSlider.heightAnchor.constraint(equalToConstant:50),
            painSlider.leadingAnchor.constraint(equalTo: slideView.leadingAnchor, constant: 4),
            painSlider.trailingAnchor.constraint(equalTo: slideView.trailingAnchor, constant: -4),

            tickMarks.topAnchor.constraint(equalTo: painSlider.bottomAnchor, constant: 4),
            tickMarks.leadingAnchor.constraint(equalTo: painSlider.leadingAnchor),
            tickMarks.trailingAnchor.constraint(equalTo: painSlider.trailingAnchor)
        ])
    }
}
