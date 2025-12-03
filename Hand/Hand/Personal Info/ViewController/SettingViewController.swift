//
//  SettingViewController.swift
//  Hand
//
//  Created by 陈爽 on 2025/4/19.
//

import UIKit

class SettingViewController: UIViewController {
    
    private let horizontalMargin:CGFloat = 20
    var userName:String
    var userEmail:String
    
    var callBack:(()->Void)?
    
    enum SectionType: CaseIterable {
        case personalInfo
        case helpCenter
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNav()
        setupUI()
    }
    
    func update(){
        let info = DataManager.shared.fetchNewestUserInfo()
        self.userName = info.name!
        self.userEmail = info.email!
        //回调至上层更新Mine
        callBack?()
    }
    
    init(name: String,email:String) {
        self.userName = name
        self.userEmail = email
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    // MARK: - UI配置
    private func setupNav() {
        self.navigationController?.navigationBar.isHidden = false
        navigationController?.navigationBar.titleTextAttributes =
        [
            .foregroundColor: UIColor.black,
            .font : UIFont.boldSystemFont(ofSize: 18)//加粗
        ]
        navigationItem.title = "设置"
    }
    
    private func setupUI() {
        self.view.addSubview(backView)
        self.view.addSubview(effectView)
        backView.frame = self.view.frame
        effectView.frame = backView.frame
        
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
        let layout = createCompositionalLayout()
        collectionView = UICollectionView(frame:.zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.register(InputCell.self, forCellWithReuseIdentifier: "InputCell")
        collectionView.register(ButtonCell.self, forCellWithReuseIdentifier: "ButtonCell")
        collectionView.register(SectionHeader.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "Header")
        collectionView.dataSource = self
        collectionView.delegate = self
        return collectionView
    }()
    
    private func createCompositionalLayout() -> UICollectionViewLayout {
        let layout = UICollectionViewCompositionalLayout { sectionIndex, _ in
            let sectionType = SectionType.allCases[sectionIndex]
            
            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .absolute(sectionType == .personalInfo ? 80 : 70)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            
            let groupSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .estimated(100)
            )
            let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitems: [item])
            group.interItemSpacing = .fixed(sectionType == .personalInfo ? 20 : 10)
            
            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = 15
            section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 30, trailing: 0)
            
            let headerSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .absolute(40)
            )
            let header = NSCollectionLayoutBoundarySupplementaryItem(
                layoutSize: headerSize,
                elementKind: UICollectionView.elementKindSectionHeader,
                alignment: .top
            )
            section.boundarySupplementaryItems = [header]
            
            return section
        }
        return layout
    }
    
    lazy var nameAlter:UIAlertController = {
        let alter = UIAlertController(title: "更改昵称", message: nil, preferredStyle: .alert)
        let textField = UITextField()
        textField.text = "请输入新的昵称"
        textField.borderStyle = .roundedRect
        textField.keyboardType = .default
        alter.addTextField { (textField) in
            textField.placeholder = "请输入新的昵称"
        }
        
        let yesAction = UIAlertAction(title: "确定", style: .default){ [self](_) in
            if let userInput = alter.textFields?.first?.text {
                print("用户输入的内容是：\(userInput)")
                let origin = DataManager.shared.fetchNewestUserInfo()
                let originData = DataTrans.shared.UserinfoToinfoModel(data: origin)
                var newData = originData
                newData.name = userInput
                let _ = DataManager.shared.addUserInfo(with: newData)
                update()
                self.collectionView.reloadData()
            }
        }
        let noAction = UIAlertAction(title: "取消", style: .cancel)
        alter.addAction(yesAction)
        alter.addAction(noAction)
        return alter
    }()
    
    lazy var emailAlter:UIAlertController = {
        let alter = UIAlertController(title: "更改邮箱", message: nil, preferredStyle: .alert)
        let textField = UITextField()
        textField.text = "请输入新的邮箱"
        textField.borderStyle = .roundedRect
        textField.keyboardType = .default
        alter.addTextField { (textField) in
            textField.placeholder = "请输入新的邮箱"
        }
        
        let yesAction = UIAlertAction(title: "确定", style: .default){ [self](_) in
            if let userInput = alter.textFields?.first?.text {
                print("用户输入的内容是：\(userInput)")
                let origin = DataManager.shared.fetchNewestUserInfo()
                let originData = DataTrans.shared.UserinfoToinfoModel(data: origin)
                var newData = originData
                newData.email = userInput
                let _ = DataManager.shared.addUserInfo(with: newData)
                update()
                self.collectionView.reloadData()
            }
        }
        let noAction = UIAlertAction(title: "取消", style: .cancel)
        alter.addAction(yesAction)
        alter.addAction(noAction)
        return alter
    }()
}

// MARK: - 数据源
extension SettingViewController: UICollectionViewDataSource,UICollectionViewDelegate {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        SectionType.allCases.count
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        let sectionType = SectionType.allCases[section]
        return sectionType == .personalInfo ? 2 : 2
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let sectionType = SectionType.allCases[indexPath.section]
        
        switch sectionType {
        case .personalInfo:
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "InputCell", for: indexPath) as! InputCell
            cell.configure(index: indexPath.item,name: userName,email: userEmail)
            cell.editAction = { [self] in
                if(indexPath.row==0){
                    self.present(nameAlter, animated: true)
                }else{
                    self.present(emailAlter, animated: true)
                }
            }
            return cell
        case .helpCenter:
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ButtonCell", for: indexPath) as! ButtonCell
            cell.configure(title: indexPath.item == 0 ? "联系我们" : "隐私与条款")
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "Header", for: indexPath) as! SectionHeader
        let title = SectionType.allCases[indexPath.section] == .personalInfo ? "个人信息" : "帮助中心"
        header.configure(title: title)
        return header
    }
}
