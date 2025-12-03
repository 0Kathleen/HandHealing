//
//  RecordViewController.swift
//  Hand
//
//  Created by 陈爽 on 2025/4/19.
//

import UIKit

class RecordViewController:UIViewController{
    
    private let cellID = "RecordcellID"
    private let horizontalMargin:CGFloat = 20
    
    var trainData:[trainModel]?
    var assessData:[assessModel]?
    var index:Int//0 代表评估记录，1 代表训练记录
    
    init(data:[trainModel],index:Int) {
        self.index = index
        self.trainData = data.reversed()
        super.init(nibName: nil, bundle: nil)
    }
    
    
    init(data:[assessModel],index:Int) {
        self.index = index
        self.assessData = data.reversed()
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNav()
        setupUI()
    }
    
    // MARK: - UI配置
    private func setupNav() {
        self.navigationController?.navigationBar.isHidden = false
        navigationController?.navigationBar.titleTextAttributes =
        [
            .foregroundColor: UIColor.black,
            .font : UIFont.boldSystemFont(ofSize: 18)//加粗
        ]
        navigationItem.title = (index==0) ? "评估记录" :"训练记录"
    }
    
    private func setupUI() {
        self.view.addSubview(backView)
        self.view.addSubview(effectView)
        backView.frame = self.view.frame
        effectView.frame = backView.frame
        //
        self.view.addSubview(collectionView)
        collectionView.translatesAutoresizingMaskIntoConstraints  = false
        NSLayoutConstraint.activate([
            collectionView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: horizontalMargin),
            collectionView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant:-horizontalMargin),
            collectionView.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant: 10),
            collectionView.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor, constant: -10)
        ])
    }
    
    lazy var backView:UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "backgroundimage")
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()
    
    lazy var effectView: UIVisualEffectView = {
        let effect = UIBlurEffect(style: UIBlurEffect.Style.light)//模糊效果
        let effectView = UIVisualEffectView(effect: effect)
        return effectView
    }()
    
    // MARK: - CollectionView配置
    lazy var collectionView:UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: UIScreen.main.bounds.width - 40, height: 90)
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 16
        collectionView = UICollectionView(frame:.zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.register(RecordCVCell.self, forCellWithReuseIdentifier: cellID)
        collectionView.dataSource = self
        collectionView.delegate = self
        return collectionView
    }()
}


extension RecordViewController:UICollectionViewDelegate,UICollectionViewDataSource{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch index{
            case 0:
            return assessData!.count
            default:
            return trainData!.count
        }
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellID, for: indexPath) as! RecordCVCell
        switch index{
            case 0:
            cell.configure(with: assessData![indexPath.item])
            default:
            cell.configure(with: trainData![indexPath.item])
        }
        
        return cell
    }
}

