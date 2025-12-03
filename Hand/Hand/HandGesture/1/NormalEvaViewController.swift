//
//  NormalEvaViewController.swift
//  Hand
//
//  Created by 陈爽 on 2025/4/21.
//

import UIKit

class NormalEvaViewController:UIViewController{
    
    var data:AssessmentModel
    var selectedScores: [Int: Int] = [:] // 用于存储每个问题的分数
    var painScore:Int
    
    init(data: AssessmentModel,score:Int) {
        self.data = data
        self.painScore = score
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = .white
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
        navigationItem.title = data.title
    }
    
    
    private func setupUI(){
        self.view.addSubview(backView)
        backView.addSubview(effectView)
        backView.frame = self.view.frame
        effectView.frame = backView.frame

        self.view.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant: 8),
            titleLabel.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            titleLabel.heightAnchor.constraint(equalToConstant: 100)
        ])
        
        self.view.addSubview(subtitleLabel)
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant:6),
            subtitleLabel.centerXAnchor.constraint(equalTo: self.view.centerXAnchor)
        ])
        
        self.view.addSubview(collectionView)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor,constant: 16),
            collectionView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor,constant: 16),
            collectionView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor,constant: -16),
            collectionView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor,constant: -100)
        ])
        
        self.view.addSubview(nextButton)
        nextButton.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            nextButton.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            nextButton.bottomAnchor.constraint(equalTo: self.view.bottomAnchor, constant: -30),
            nextButton.widthAnchor.constraint(equalToConstant: 291),
            nextButton.heightAnchor.constraint(equalToConstant: 45)
        ])
    }
    
    lazy var backView:UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "backNew")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    lazy var effectView: UIVisualEffectView = {
        let effect = UIBlurEffect(style: UIBlurEffect.Style.light)//模糊效果
        let effectView = UIVisualEffectView(effect: effect)
        return effectView
    }()
    
    lazy var titleLabel:UILabel = {
        let label = UILabel()
        label.text = data.label
        label.numberOfLines = 0
        label.font = .boldSystemFont(ofSize: 32)
        label.textColor = .black
        label.textAlignment = .left
        return label
    }()
    
    lazy var subtitleLabel:UILabel = {
        let label = UILabel()
        label.text = "0分：完全没有问题 / 可轻松完成\n1分：轻微困难 / 偶尔不适\n2分：中等困难 / 有些痛感\n3分：明显困难 / 经常疼痛\n4分：完全做不到 / 持续剧烈疼痛"
        label.numberOfLines = 5
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.textAlignment = .left
        return label
    }()
    
    lazy var collectionView :UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: CFWidth-32, height: 100)
        layout.minimumLineSpacing = 10
        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collection.backgroundColor = .clear
        collection.isScrollEnabled = false
        collection.register(NormalCell.self, forCellWithReuseIdentifier: "NormalID")
        collection.delegate = self
        collection.dataSource = self
        collection.isScrollEnabled = true
        return collection
    }()
    
    
    lazy var nextButton:UIButton = {
        let button = UIButton()
        button.setTitle("进行评估", for: .normal)
        button.titleLabel?.textColor = .white
        button.titleLabel?.textAlignment = .center
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18)
        button.backgroundColor = .orange
        button.addTarget(self, action: #selector(clickNextBtn), for: .touchUpInside)
        button.layer.cornerRadius = 8
        return button
    }()
    
    @objc func clickNextBtn(){
        //计算平均值
        let sum = selectedScores.values.reduce(0, +) + painScore
        let average : Double = Double(sum)/17.0
        // 格式化为两位小数
        let formattedAverage = String(format: "%.2f", average)
        print(formattedAverage)
    
        //获取personVC设置代理，并push
        if let tabBarVC = self.tabBarController,
           let viewControllers = tabBarVC.viewControllers,
           let personNavVC = viewControllers.last as? UINavigationController,
           let personVC = personNavVC.viewControllers.first as? PersonalViewController {
            
            let finishVC = finishViewController(data: Double(formattedAverage)!)
            finishVC.delegate = personVC
            print("finshVC . delegate = personVC")
            self.navigationController?.pushViewController(finishVC, animated: true)
        }
    }
    
}
extension NormalEvaViewController:UICollectionViewDelegate,UICollectionViewDataSource{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return data.questions.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "NormalID", for: indexPath) as! NormalCell
        // 设置单元格的初始状态
        if let selectedScore = selectedScores[indexPath.row] {
            cell.setSelectedScore(selectedScore)
        }else{
            cell.resetSelection()
        }
        
        cell.configure(titleName: data.questions[indexPath.row])
        cell.buttonClicked = { [weak self] score in
            guard let self = self else { return }
            // 使用问题的索引作为键，分数作为值
            self.selectedScores[indexPath.row] = score
        }
        return cell
    }
}
