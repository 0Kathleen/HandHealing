//
//  ViewController.swift
//  MediCare AI
//
//  Created by z 易智鑫 on 2025/4/2.
//


import UIKit
import Foundation
import AVFoundation

struct ChatCompletionResponse1: Codable {
    let choices: [Choice]
    
    struct Choice: Codable {
        let message: APIMessage
    }
}

struct APIMessage: Codable {
    let role: String
    let content: String
}

struct AppMessage {
    let role: String
    let content: String
    let timestamp: Date
    let isIncoming: Bool
}

class AIViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, UITextViewDelegate {

    private var messages: [AppMessage] = []
    private let speechSynthesizer = AVSpeechSynthesizer() // 创建语音合成器
    private var messageInputViewBottomConstraint: NSLayoutConstraint?
    private var sendButtonBottomConstraint: NSLayoutConstraint?
    
    private lazy var tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ChatCell.self, forCellReuseIdentifier: "ChatCell")
        tableView.tableFooterView = UIView() // Hide extra separators
        tableView.estimatedRowHeight = 44
        tableView.rowHeight = UITableView.automaticDimension
        return tableView
    }()
    
    private lazy var messageInputView: UITextView = {
        let textView = UITextView()
        textView.layer.cornerRadius = 15
        textView.layer.borderWidth = 1
        textView.layer.borderColor = UIColor.lightGray.cgColor
        textView.clipsToBounds = true
        textView.translatesAutoresizingMaskIntoConstraints = false
        textView.backgroundColor = UIColor(white: 0.95, alpha: 1)
        textView.font = UIFont.systemFont(ofSize: 16)
        textView.textColor = .black
        textView.layer.shadowColor = UIColor.black.cgColor
        textView.layer.shadowOpacity = 0.1
        textView.layer.shadowRadius = 5
        textView.layer.shadowOffset = CGSize(width: 0, height: 2)
        textView.textContainerInset = UIEdgeInsets(top: 10, left: 15, bottom: 10, right: 15) // 调整内边距
        // 占位符样式
        textView.text = "请描述您的症状..."
        textView.textColor = UIColor.lightGray
        textView.delegate = self // 使能占位符消失的功能
        textView.delegate = self
        return textView
    }()
    
    private lazy var loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .blue // 设置加载动画颜色
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()

    private lazy var sendButton: UIButton = {
        let button = UIButton()
        let image = UIImage(named: "send_icon")
        button.setImage(image, for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(handleSend), for: .touchUpInside)
        button.widthAnchor.constraint(equalToConstant: 40).isActive = true
        button.heightAnchor.constraint(equalToConstant: 40).isActive = true
        button.layer.cornerRadius = 20
        button.clipsToBounds = true
        return button
    }()
    
    private lazy var newChatButton: UIBarButtonItem = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "new_chat_icon"), for: .normal)
        button.addTarget(self, action: #selector(startNewChat), for: .touchUpInside)
        button.frame = CGRect(x: 0, y: 0, width: 50, height: 50)
        return UIBarButtonItem(customView: button)
    }()

    private lazy var logoView: UIView = {
            let view = UIView()
            let imageView = UIImageView(image: UIImage(named: "logo"))
            imageView.contentMode = .scaleAspectFit
            imageView.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(imageView)
            
            NSLayoutConstraint.activate([
                imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                imageView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
                imageView.widthAnchor.constraint(equalToConstant: 30),
                imageView.heightAnchor.constraint(equalToConstant: 30)
            ])
            
            return view
        }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        //self.title = "MediCare AI"
        view.backgroundColor = .white
        setupLayout()
        setupNavigationBar()
        TableViewBackground()
        tableView.separatorStyle = .none
        navigationItem.rightBarButtonItem = newChatButton
        NotificationCenter.default.addObserver(self, selector: #selector(handleKeyboardWillShow(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleKeyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        
        //收起键盘
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false // 保留其他点击功能
        view.addGestureRecognizer(tapGesture)
        
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    // 当用户开始输入时，移除占位文字
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.textColor == UIColor.lightGray {
            textView.text = ""
            textView.textColor = UIColor.darkText
        }
    }

    // 恢复占位文字
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            textView.text = "请描述您的症状..."
            textView.textColor = UIColor.lightGray
        }
    }
    
    private func setupNavigationBar() {
            let titleContainer = UIView()
            let logoImageView = UIImageView(image: UIImage(named: "logo"))
            logoImageView.contentMode = .scaleAspectFit
            logoImageView.translatesAutoresizingMaskIntoConstraints = false
            titleContainer.addSubview(logoImageView)
            
            let titleLabel = UILabel()
            titleLabel.text = "MediCare AI"
            titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
            titleLabel.translatesAutoresizingMaskIntoConstraints = false
            titleContainer.addSubview(titleLabel)
            NSLayoutConstraint.activate([
                logoImageView.leadingAnchor.constraint(equalTo: titleContainer.leadingAnchor),
                logoImageView.centerYAnchor.constraint(equalTo: titleContainer.centerYAnchor),
                logoImageView.widthAnchor.constraint(equalToConstant: 30),
                logoImageView.heightAnchor.constraint(equalToConstant: 30),
                
                titleLabel.leadingAnchor.constraint(equalTo: logoImageView.trailingAnchor, constant: 8),
                titleLabel.centerYAnchor.constraint(equalTo: titleContainer.centerYAnchor),
                titleLabel.trailingAnchor.constraint(equalTo: titleContainer.trailingAnchor)
            ])
            
            // 设置导航栏左侧项目
            navigationItem.leftBarButtonItem = UIBarButtonItem(customView: titleContainer)
            
            // 设置右侧新建聊天按钮
            navigationItem.rightBarButtonItem = newChatButton
            
            // 移除默认标题（因为我们已经自定义了）
            navigationItem.title = nil
        }
    
    @objc private func startNewChat() {
        let alert = UIAlertController(title: "新会话",
                                    message: "确定要开始新的对话吗？当前对话内容将被清空",
                                    preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "新会话", style: .destructive, handler: { _ in
            // 清空消息数组
            self.messages.removeAll()
            // 刷新表格
            self.tableView.reloadData()
            // 停止正在播放的语音
            self.speechSynthesizer.stopSpeaking(at: .immediate)
        }))
        present(alert, animated: true)
    }
    
    @objc private func handleKeyboardWillShow(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let animationDuration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval else {
            return
        }
        
        let keyboardHeight = keyboardFrame.height
        print(keyboardHeight)
        
        // 调整这个值可以控制输入框与键盘的距离
        let desiredPadding: CGFloat = 5  // 输入框距离键盘顶部的间距
        
        UIView.animate(withDuration: animationDuration) {
            self.messageInputViewBottomConstraint?.constant = -keyboardHeight - desiredPadding + 75
            self.sendButtonBottomConstraint?.constant = self.messageInputViewBottomConstraint!.constant
            self.view.layoutIfNeeded()
        }
    }

    @objc private func handleKeyboardWillHide(_ notification: Notification) {
        guard let animationDuration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval else {
            return
        }
        
        UIView.animate(withDuration: animationDuration) {
            self.messageInputViewBottomConstraint?.constant = -10
            self.sendButtonBottomConstraint?.constant = -10
            self.view.layoutIfNeeded()
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    private func TableViewBackground() {
        let backgroundImage = UIImage(named: "backgroundimage")
        let backgroundImageView = UIImageView(image: backgroundImage)
        backgroundImageView.contentMode = .scaleAspectFill
        tableView.backgroundView = backgroundImageView
    }
    
    private func setupLayout() {
        view.addSubview(tableView)
        view.addSubview(messageInputView)
        view.addSubview(sendButton)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: messageInputView.topAnchor, constant: -10),
            
            messageInputView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            messageInputView.trailingAnchor.constraint(equalTo: sendButton.leadingAnchor, constant: -10),
            messageInputView.heightAnchor.constraint(equalToConstant: 40),
            
            sendButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            sendButton.widthAnchor.constraint(equalToConstant: 40),
            sendButton.heightAnchor.constraint(equalToConstant: 40),
        ])
        
        // 单独设置底部约束并保存引用
        messageInputViewBottomConstraint = messageInputView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10)
        sendButtonBottomConstraint = sendButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10)
        
        messageInputViewBottomConstraint?.isActive = true
        sendButtonBottomConstraint?.isActive = true
    }
    
    @objc private func handleSend() {
        guard let text = messageInputView.text, !text.isEmpty else { return }
        let outgoingMessage = AppMessage(role: "User", content: text, timestamp: Date(), isIncoming: false)
        messages.append(outgoingMessage)
        tableView.reloadData()
        messageInputView.text = ""
        let scenario = "患者与医生的对话" // 定义场景
        let maxTextLength = 50
        APIManager.shared.sendChatRequest(userInput: text, scenario: scenario, maxTextLength: maxTextLength) { result in
            switch result {
            case .success(let responseContent):
                print(responseContent)
                let cleanedResponse = responseContent.replacingOccurrences(of: "*", with: "")
                let incomingMessage = AppMessage(role: "moonshot-v1-8k", content: cleanedResponse, timestamp: Date(), isIncoming: true)
                DispatchQueue.main.async {
                    self.messages.append(incomingMessage)
                    self.tableView.reloadData()
                    
                    // 调用语音合成器读取返回的文本
                    self.speak(text: cleanedResponse)
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    print("请求错误: \(error.localizedDescription)")
                }
            }
        }
    }
    
    // 语音合成
    private func speak(text: String) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "zh-CN") // 设置为中文（也可以改为其他语言）
        speechSynthesizer.speak(utterance)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return messages.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ChatCell", for: indexPath) as! ChatCell
        let message = messages[indexPath.row]
        cell.configure(with: message)
        return cell
    }
}

class ChatCell: UITableViewCell {
    
    private let avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 20
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let messageLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.font = UIFont.systemFont(ofSize: 16)
        label.lineBreakMode = .byWordWrapping
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let bubbleView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 15
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let customSelectedBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.clear
        return view
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        self.selectedBackgroundView = customSelectedBackgroundView
        contentView.addSubview(avatarImageView)
        contentView.addSubview(bubbleView)
        bubbleView.addSubview(messageLabel)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with message: AppMessage) {
        messageLabel.text = message.content
        let isIncoming = message.isIncoming
        messageLabel.textAlignment = isIncoming ? .left : .left
        avatarImageView.image = UIImage(named: isIncoming ? "ai_avatar" : "user_avatar")
        bubbleView.backgroundColor = isIncoming ? UIColor.white.withAlphaComponent(1.0) : UIColor.green.withAlphaComponent(0.7)

        
        // 先移除所有约束
        avatarImageView.removeFromSuperview()
        bubbleView.removeFromSuperview()
        messageLabel.removeFromSuperview()
        
        contentView.addSubview(avatarImageView)
        contentView.addSubview(bubbleView)
        bubbleView.addSubview(messageLabel)
        
        if isIncoming {
            NSLayoutConstraint.activate([
                avatarImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
                avatarImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
                avatarImageView.widthAnchor.constraint(equalToConstant: 40),
                avatarImageView.heightAnchor.constraint(equalToConstant: 40),
                
                bubbleView.leadingAnchor.constraint(equalTo: avatarImageView.trailingAnchor, constant: 10),
                bubbleView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
                bubbleView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
                bubbleView.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -60),
                
                messageLabel.topAnchor.constraint(equalTo: bubbleView.topAnchor, constant: 10),
                messageLabel.bottomAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: -10),
                messageLabel.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: 15),
                messageLabel.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -15)
            ])
        } else {
            NSLayoutConstraint.activate([
                avatarImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
                avatarImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
                avatarImageView.widthAnchor.constraint(equalToConstant: 40),
                avatarImageView.heightAnchor.constraint(equalToConstant: 40),
                
                bubbleView.trailingAnchor.constraint(equalTo: avatarImageView.leadingAnchor, constant: -10),
                bubbleView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
                bubbleView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
                bubbleView.leadingAnchor.constraint(greaterThanOrEqualTo: contentView.leadingAnchor, constant: 60),
                
                messageLabel.topAnchor.constraint(equalTo: bubbleView.topAnchor, constant: 10),
                messageLabel.bottomAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: -10),
                messageLabel.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: 15),
                messageLabel.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -15)
            ])
        }
    }
}


class APIManager {
    static let shared = APIManager()
    private let apiURL = "https://api.moonshot.cn/v1/chat/completions"
    private let apiKey = "sk-SCqR38PT6Sr8qW9wcF2AvdgOCNi8jYcf7NeELSifdgNJtmFL"

    private init() {}

    func sendChatRequest(userInput: String, scenario: String, maxTextLength: Int, completion: @escaping (Result<String, Error>) -> Void) {
        guard let url = URL(string: apiURL) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let requestBody: [String: Any] = [
            "model": "moonshot-v1-8k",
            "scenario": scenario,
            "messages": [
                [
                    "role": "system",
                    "content": "你是医疗助手Kimi，请用自然语言回复，不要使用*、&等特殊符号。回答要简洁、口语化，像医生对患者说话一样。"
                ],
                [
                    "role": "user",
                    "content": userInput
                ]
            ],
            "temperature": 0.7,
            "maxTextLength": maxTextLength // 添加字数限制参数
        ]

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody, options: [])
        } catch {
            completion(.failure(error))
            return
        }

        let session = URLSession.shared
        let task = session.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                let statusCodeError = NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Server error or invalid response"])
                completion(.failure(statusCodeError))
                return
            }

            guard let data = data else {
                let noDataError = NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No data received"])
                completion(.failure(noDataError))
                return
            }

            do {
                let chatResponse = try JSONDecoder().decode(ChatCompletionResponse1.self, from: data)
                let messageContent = chatResponse.choices.first?.message.content ?? "No content"
                completion(.success(messageContent))
            } catch {
                completion(.failure(error))
            }
        }

        task.resume()
    }
}
