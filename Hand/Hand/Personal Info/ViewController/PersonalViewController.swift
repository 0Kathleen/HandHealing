//
//  PersonalViewController.swift
//  Hand
//
//  Created by 陈爽 on 2025/4/19.
//

import UIKit

struct OptionItem {
    let title: String
    let subtitle: String
}

class PersonalViewController:UIViewController {
    
    private let horizontalMargin:CGFloat = 20.0
    private let verticalMargin:CGFloat = 26.0
    let cellID = "OptionCell"
    
    var email:String
    var image:String
    var name:String
    var times:Int16
    var totalTime:Int16
    var totalTimeString:String
    
    let optionsData = [
        OptionItem(title: "个人档案", subtitle: "评估记录数量：0"),
        OptionItem(title: "训练记录", subtitle: "记录数量：0"),
        OptionItem(title: "设置", subtitle: "昵称，邮箱，反馈")
    ]
    
    init(infoData: infoModel) {
        self.email = infoData.email
        self.image = infoData.image
        self.name = infoData.name
        self.times = infoData.times
        self.totalTime = infoData.totalTime
        let minus = self.totalTime / 60
        let miao = self.totalTime % 60
        var timeString:String = ""
        if(minus>0){
            timeString = "\(minus) 分 \(miao)秒"
        }else{
            timeString = "\(miao)秒"
        }
        self.totalTimeString = timeString
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configUI()
    }
    
    private func updateInfo(){
        let data = DataManager.shared.fetchNewestUserInfo()
        self.email = data.email!
        self.image = data.image!
        self.name = data.name!
        self.times = data.times
        self.totalTime = data.totalTime
        //进行处理
        let minus = self.totalTime / 60
        let miao = self.totalTime % 60
        var timeString:String = ""
        if(minus>0){
            timeString = "\(minus) 分 \(miao)秒"
        }else{
            timeString = "\(miao)秒"
        }
        print(times)
        print(timeString)
        //获取到label才能正确更新
        if let valueLabel = NumView.subviews.first(where: { $0 is UIStackView })?.subviews.last as? UILabel {
             valueLabel.text = String(self.times)
        }
        if let valueLabel = TimeView.subviews.first(where: { $0 is UIStackView })?.subviews.last as? UILabel {
             valueLabel.text = String(timeString)
        }
        
        avatarImageView.image = UIImage(named:image)
        informationLabel.text = name
        emailLabel.text = email
        self.collectionView.reloadData()
    }
    func updateInfoEvaluation(){
        self.collectionView.reloadData()
    }
    private func configUI(){
        self.view.addSubview(backView)
        backView.addSubview(effectView)
        backView.frame = self.view.frame
        effectView.frame = backView.frame
        //
        self.view.addSubview(label1)
        label1.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label1.topAnchor.constraint(equalTo: self.view.topAnchor, constant: 65),
            label1.heightAnchor.constraint(equalToConstant: 22),
            label1.widthAnchor.constraint(equalToConstant: CFWidth)
        ])
        //
        profileView.addSubview(avatarImageView)
        profileView.addSubview(informationLabel)
        profileView.addSubview(emailLabel)
        self.view.addSubview(profileView)
        self.view.addSubview(NumView)
        self.view.addSubview(TimeView)
        self.view.addSubview(collectionView)
        
        profileView.translatesAutoresizingMaskIntoConstraints = false
        avatarImageView.translatesAutoresizingMaskIntoConstraints = false
        informationLabel.translatesAutoresizingMaskIntoConstraints = false
        emailLabel.translatesAutoresizingMaskIntoConstraints = false
        NumView.translatesAutoresizingMaskIntoConstraints = false
        TimeView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            profileView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: horizontalMargin),
            profileView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -horizontalMargin),
            profileView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: verticalMargin),
            profileView.heightAnchor.constraint(equalToConstant: 120),

            avatarImageView.leadingAnchor.constraint(equalTo: profileView.leadingAnchor, constant: 2*horizontalMargin),
            avatarImageView.centerYAnchor.constraint(equalTo: profileView.centerYAnchor),
            avatarImageView.heightAnchor.constraint(equalToConstant: 80),
            avatarImageView.widthAnchor.constraint(equalTo: avatarImageView.heightAnchor),

            informationLabel.leadingAnchor.constraint(equalTo: avatarImageView.trailingAnchor, constant: 20),
            informationLabel.trailingAnchor.constraint(lessThanOrEqualTo: profileView.trailingAnchor, constant: -20),
            informationLabel.topAnchor.constraint(equalTo: avatarImageView.topAnchor,constant: 15),

            emailLabel.leadingAnchor.constraint(equalTo: informationLabel.leadingAnchor),
            emailLabel.trailingAnchor.constraint(equalTo: informationLabel.trailingAnchor),
            emailLabel.topAnchor.constraint(equalTo: informationLabel.bottomAnchor, constant: 8),
            
            NumView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor,constant: horizontalMargin),
            NumView.topAnchor.constraint(equalTo: profileView.bottomAnchor, constant: 20),
            NumView.widthAnchor.constraint(equalToConstant:(CFWidth-70)/2),
            NumView.heightAnchor.constraint(equalToConstant: 100),
            
            TimeView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor,constant: -horizontalMargin),
            TimeView.topAnchor.constraint(equalTo: NumView.topAnchor),
            TimeView.widthAnchor.constraint(equalTo: NumView.widthAnchor),
            TimeView.heightAnchor.constraint(equalTo: NumView.heightAnchor),
            
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: horizontalMargin),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -horizontalMargin),
            collectionView.topAnchor.constraint(equalTo: NumView.bottomAnchor, constant: 30),
            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    lazy var label1:UILabel = {
        let label1 = UILabel()
        label1.text = "个人页面"
        label1.textAlignment = .center
        label1.textColor = UIColor.black
        label1.font = UIFont.boldSystemFont(ofSize: 18)//加粗
        return label1
    }()
    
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
    
    lazy var profileView: UIView = {
        let view = UIView()
        view.backgroundColor = .blue
        view.layer.cornerRadius = 16
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.1
        view.layer.shadowOffset = CGSize(width: 0, height: 4)
        view.layer.shadowRadius = 12
        return view
    }()
    lazy var avatarImageView:UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(named:image)
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 40
        return iv
    }()
    lazy var informationLabel:UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.text = name
        label.textColor = UIColor.primaryText
        label.font = UIFont.systemFont(ofSize: 20)
        return label
    }()
    lazy var emailLabel:UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.text = email
        label.textColor = UIColor.secondaryText
        label.font = UIFont.systemFont(ofSize: 14)
        return label
    }()
    
    lazy var NumView = createInfoCard(title: "训练次数", value: String(times), color: .orange)
    lazy var TimeView = createInfoCard(title: "训练时长", value: self.totalTimeString, color: .orange)
    
    lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 20
        layout.itemSize = CGSize(width: UIScreen.main.bounds.width - 40, height: 80)
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.register(OptionCell.self, forCellWithReuseIdentifier: cellID)
        cv.backgroundColor = .clear
        cv.showsVerticalScrollIndicator = false
        cv.dataSource = self
        cv.delegate = self
        return cv
    }()
    private func createInfoCard(title: String, value: String, color: UIColor) -> UIView {
        let card = UIView()
        card.backgroundColor = color
        card.layer.cornerRadius = 16
        card.layer.shadowColor = UIColor.black.cgColor
        card.layer.shadowOpacity = 0.1
        card.layer.shadowOffset = CGSize(width: 0, height: 4)
        card.layer.shadowRadius = 12
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.textAlignment  = .center
        titleLabel.font = UIFont.systemFont(ofSize:16)
        titleLabel.textColor = .white
        
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.textAlignment  = .center
        valueLabel.font = .systemFont(ofSize: 24, weight: .bold)
        valueLabel.textColor = .white
        
        let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        card.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            stack.centerXAnchor.constraint(equalTo:card.centerXAnchor)
        ])
        
        return card
    }
}
// MARK: - CollectionView Delegate
extension PersonalViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return optionsData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "OptionCell", for: indexPath) as! OptionCell
        if indexPath.row == 1{
            //更新数据
            let num = DataManager.shared.fetchNewestUserInfo().times
            cell.configure(with: OptionItem(title: "训练记录", subtitle: "记录数量：\(num)"))
        }else if indexPath.row==0{
            //更新个数
            let data:[AssessRecord] = DataManager.shared.fetchAllAssessRecord()
            cell.configure(with: OptionItem(title: "个人档案", subtitle: "评估记录数量：\(data.count)"))
        }else{
            cell.configure(with: optionsData[indexPath.row])
        }
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if (indexPath.row==0){
            //评估记录
            let rawData:[AssessRecord] = DataManager.shared.fetchAllAssessRecord()
            let data = DataTrans.shared.AssessRecordtoAssessModel(data: rawData)
            let RecordVC = RecordViewController(data: data,index: indexPath.row)
            self.navigationController?.pushViewController(RecordVC, animated: true)
        }else if(indexPath.row == 1){
            //训练记录
            let rawData:[TrainRecord] = DataManager.shared.fetchAllTrainRecord()
            let data = DataTrans.shared.TrainRecordtoTrainModel(data: rawData)
            let RecordVC = RecordViewController(data: data,index: indexPath.row)
            self.navigationController?.pushViewController(RecordVC, animated: true)
        }else if(indexPath.row == 2){
            let info = DataManager.shared.fetchNewestUserInfo()
            let infoData = DataTrans.shared.UserinfoToinfoModel(data: info)
            let SetVC = SettingViewController(name:infoData.name,email:infoData.email)
            SetVC.callBack = {[self] in
                updateInfo()
            }
            self.navigationController?.pushViewController(SetVC, animated: true)
        }
    }
}
extension PersonalViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 0, left: 5, bottom: 5, right: 5)
    }
}
//
extension PersonalViewController:TrainViewControllerDelegate{
    func MineShouldUpdate() {
        print("代理生效，更新个人页面数据")
        updateInfo()
    }
}
extension PersonalViewController:FinishViewControllerDelegate{
    func MineShouldUpdateEvaluation() {
        print("代理生效，更新个人页面数据 评估")
        updateInfoEvaluation()
    }
}
