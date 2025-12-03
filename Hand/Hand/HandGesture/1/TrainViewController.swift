//
//  TrainViewController.swift
//  HandGesture
//
//  Created by 陈爽 on 2025/3/26.
//

import UIKit



class TrainViewController:UIViewController{
    
    weak var delegate: TrainViewControllerDelegate?
    
    func updatePersonalViewDatas(){
        print("到达Train页面，即将调用代理方法")
        delegate?.MineShouldUpdate()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNav()
        setupUI()
    }
    /*导航栏的title会继承到tabbar，所以我改了一下*/
    private func setupNav(){
        self.navigationController?.navigationBar.isHidden = false
        let evaluationButton = UIBarButtonItem(image: UIImage(systemName: "pencil.and.list.clipboard"), style: .plain, target: self, action: #selector(clickEvaluationBtn))
        self.navigationItem.rightBarButtonItem = evaluationButton
    }
    
    private func setupUI(){
        self.view.addSubview(backView)
        backView.addSubview(effectView)
        backView.addSubview(label)
        backView.addSubview(label1)
        backView.addSubview(image)
        backView.addSubview(collectionView)
        
        backView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            backView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            backView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            backView.topAnchor.constraint(equalTo: self.view.topAnchor),
            backView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
        ])
        
        effectView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            effectView.leadingAnchor.constraint(equalTo: self.backView.leadingAnchor),
            effectView.trailingAnchor.constraint(equalTo: self.backView.trailingAnchor),
            effectView.topAnchor.constraint(equalTo: self.backView.topAnchor),
            effectView.bottomAnchor.constraint(equalTo: self.backView.bottomAnchor),
        ])
        
        label1.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label1.topAnchor.constraint(equalTo: self.view.topAnchor, constant: 65),
            label1.heightAnchor.constraint(equalToConstant: 22),
            label1.centerXAnchor.constraint(equalTo: self.view.centerXAnchor)
        ])
        
        label.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            label.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor,constant: 20),
            label.heightAnchor.constraint(equalToConstant: 20),
            label.widthAnchor.constraint(equalToConstant:CFWidth)
        ])
        
        image.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            image.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            image.topAnchor.constraint(equalTo: self.label.bottomAnchor,constant: 30),
            image.heightAnchor.constraint(equalToConstant: 120),
            image.widthAnchor.constraint(equalToConstant:200)
        ])
        
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            collectionView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            collectionView.topAnchor.constraint(equalTo: self.image.bottomAnchor,constant: 39),
            collectionView.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor,constant: -39),
        ])
    }
    
    lazy var label1:UILabel = {
        let label1 = UILabel()
        label1.text = "手部康复训练"
        label1.textAlignment = .center
        label1.textColor = UIColor.black
        label1.font = UIFont.boldSystemFont(ofSize: 18)//加粗
        return label1
    }()
    
    lazy var label:UILabel = {
        let label = UILabel()
        label.text = "每一次练习都是进步的开始"
        label.textAlignment = .center
        label.textColor = UIColor.hexColor(hexValue: 0x4B5563)
        label.font = UIFont.systemFont(ofSize: 14)
        return label
    }()
    lazy var image:UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(named: "doctorImage")
        return iv
    }()
    lazy var collectionView:UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.itemSize = CollectionCellSize
        layout.minimumLineSpacing = 16
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.register(TrainCell.self, forCellWithReuseIdentifier: "TrainCellID")
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .clear
        collectionView.delaysContentTouches = false
        return collectionView
    }()
    lazy var backView:UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(named: "background")
        iv.isUserInteractionEnabled = true//一定要设置为true，否则无法处理点击事件
        return iv
    }()
    lazy var effectView: UIVisualEffectView = {
        let effect = UIBlurEffect(style: UIBlurEffect.Style.light)//模糊效果
        let effectView = UIVisualEffectView(effect: effect)
        return effectView
    }()
    //点击重新测评
    @objc func clickEvaluationBtn(){
        let view = EvaluateViewController()
        view.hidesBottomBarWhenPushed = true//隐藏底部标签栏
        self.navigationController?.pushViewController(view, animated: true)
    }
}

extension TrainViewController:UICollectionViewDelegate,UICollectionViewDataSource{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 3
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TrainCellID", for: indexPath) as! TrainCell
        cell.configure(withIndex:indexPath.row)
        cell.buttonClicked = {
            let cameraVC = CameraViewController(index:indexPath.row)
            cameraVC.modalPresentationStyle = .overFullScreen
            self.present(cameraVC, animated: true)
                            print("cliked!")
            //在view出来了再去获取gestureVC
            let gestureVC = cameraVC.children.first(where: { $0 is GestureViewController }) as? GestureViewController
            gestureVC?.callBackTrainVC = { [self] in
                 //通知主页面更新
                print("here!")
                updatePersonalViewDatas()
            }
        }
        return cell
    }
}
