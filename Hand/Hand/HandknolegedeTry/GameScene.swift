import SpriteKit
import GameplayKit

class GameScene: SKScene {
    
    private var label: SKLabelNode?
    private var spinnyNode: SKShapeNode?
    private var D: SKSpriteNode!
    private var X: SKSpriteNode!
    private var Y: SKSpriteNode!
    
    private var cardD: SKSpriteNode!
    private var cardX: SKSpriteNode!
    private var cardY: SKSpriteNode!
    
    private var enlargedNode: SKSpriteNode?  // 记录当前放大的图像
    private var glowNodes: [SKSpriteNode: SKShapeNode] = [:]  // 记录每个图像的流光效果
    
    override func didMove(to view: SKView) {
        self.backgroundColor = .gray  // 设置背景色为灰色
        
        D = self.childNode(withName: "D") as? SKSpriteNode
        X = self.childNode(withName: "X") as? SKSpriteNode
        Y = self.childNode(withName: "Y") as? SKSpriteNode
        cardD = self.childNode(withName: "cardD") as? SKSpriteNode
        cardX = self.childNode(withName: "cardX") as? SKSpriteNode
        cardY = self.childNode(withName: "cardY") as? SKSpriteNode
        
        // 设置初始状态为消失
        cardD.alpha = 0
        cardX.alpha = 0
        cardY.alpha = 0
        
        // 创建流光动画
        createGlowEffect(for: D)
        createGlowEffect(for: X)
        createGlowEffect(for: Y)
    }
    
    func createGlowEffect(for node: SKSpriteNode) {
        // 创建一个光圈，作为流光效果
        let glow = SKShapeNode(circleOfRadius: 50)
        glow.strokeColor = .white
        glow.fillColor = .clear
        glow.lineWidth = 2
        glow.alpha = 1
        glow.position = node.position
        glow.zPosition = 3  // 确保上方
        
        //无限循环
        let pulseAction = SKAction.sequence([
            SKAction.scale(to: 1.2, duration: 1.0),
            SKAction.scale(to: 1.0, duration: 1.0)
        ])
        let pulseLoop = SKAction.repeatForever(pulseAction)
        glow.run(pulseLoop)
        
        //添加到场景
        self.addChild(glow)
        
        //保存效果与图像的关联
        glowNodes[node] = glow
    }
    
    func hideGlowEffect(for node: SKSpriteNode) {
        if let glow = glowNodes[node] {
            glow.run(SKAction.fadeOut(withDuration: 0.2))
        }
    }
    
    func showGlowEffect(for node: SKSpriteNode) {
        if let glow = glowNodes[node] {
            glow.run(SKAction.fadeIn(withDuration: 0.2))
        }
    }

    func showCard(for node: SKSpriteNode) {
        // 显示对应card 加动画
        let card = (node == D) ? cardD : (node == X) ? cardX : cardY
        card?.run(SKAction.fadeIn(withDuration: 0.2))
    }
    
    func hideCard(for node: SKSpriteNode) {
        // 隐藏
        let card = (node == D) ? cardD : (node == X) ? cardX : cardY
        card?.run(SKAction.fadeOut(withDuration: 0.2))
    }
    
    func touchDown(atPoint pos: CGPoint) {
        // 判断点击的位置 图像
        let nodesAtTouch = [D, X, Y].compactMap { $0 }.filter { $0.contains(pos) }
        
        if let clickedNode = nodesAtTouch.first {
            // 如果已经有一个图像放大，缩小它并恢复效果
            if let enlargedNode = enlargedNode {
                enlargedNode.run(SKAction.scale(to: 1.0, duration: 0.2))
                enlargedNode.zPosition = 1
                showGlowEffect(for: enlargedNode)
                hideCard(for: enlargedNode)  // 隐藏上一个卡片
            }
            
            // 如果点击的是未放大的图像，放大它并隐藏效果
            if clickedNode != enlargedNode {
                clickedNode.run(SKAction.scale(to: 1.3, duration: 0.2))
                clickedNode.zPosition = 4
                enlargedNode = clickedNode  //
                
                // 隐藏效果
                hideGlowEffect(for: clickedNode)
                showCard(for: clickedNode)  // 显示对应的卡片
            } else {
                // 如果点击的是已经放大的图像，缩小它并恢复效果
                clickedNode.run(SKAction.scale(to: 1.0, duration: 0.2))
                clickedNode.zPosition = 1
                enlargedNode = nil
                
                // 重新显示效果
                showGlowEffect(for: clickedNode)
                hideCard(for: clickedNode)  // 隐藏对应的卡片
            }
        } else {
            // 如果点击了空白区域，缩小当前放大的图像并恢复效果
            if let enlargedNode = enlargedNode {
                enlargedNode.run(SKAction.scale(to: 1.0, duration: 0.2))
                enlargedNode.zPosition = 1
                self.enlargedNode = nil
                
                // 重新显示效果
                showGlowEffect(for: enlargedNode)
                hideCard(for: enlargedNode)  // 隐藏对应的卡片
            }
        }
    }
    
    func touchUp(atPoint pos: CGPoint) {
        // 不再需要缩小，放大与缩小在touchDown里处理
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let label = self.label {
            label.run(SKAction.init(named: "Pulse")!, withKey: "fadeInOut")
        }
        for t in touches { self.touchDown(atPoint: t.location(in: self)) }
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        // 触摸结束
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        // 触摸取消
    }
    
    func distance(from pointA: CGPoint, to pointB: CGPoint) -> CGFloat {
        return hypot(pointA.x - pointB.x, pointA.y - pointB.y)
    }
}
