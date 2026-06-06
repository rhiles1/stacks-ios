import SwiftUI
import SceneKit
import UIKit

enum GamePhase {
    case ready
    case playing
    case ended
}

/// A single block in the 3D tower. Positions are stored as the block's center.
private final class TowerBlock {
    enum Axis { case x, z }

    let index: Int
    var width: Float
    var depth: Float
    let height: Float
    var center: SCNVector3
    let plane: Axis
    let color: UIColor
    let node: SCNNode
    var isActive: Bool
    var speed: Float   // units per second (magnitude)

    init(index: Int, width: Float, depth: Float, height: Float,
         center: SCNVector3, plane: Axis, color: UIColor, isActive: Bool, speed: Float) {
        self.index = index
        self.width = width
        self.depth = depth
        self.height = height
        self.center = center
        self.plane = plane
        self.color = color
        self.isActive = isActive
        self.speed = speed

        let box = SCNBox(width: CGFloat(width), height: CGFloat(height),
                         length: CGFloat(depth), chamferRadius: 0.06)
        let material = SCNMaterial()
        material.diffuse.contents = color
        material.lightingModel = .lambert
        box.firstMaterial = material
        let node = SCNNode(geometry: box)
        node.position = center
        self.node = node
    }

    var workingDimension: Float {
        get { plane == .x ? width : depth }
        set { if plane == .x { width = newValue } else { depth = newValue } }
    }

    func planeValue(of v: SCNVector3) -> Float { plane == .x ? v.x : v.z }
}

@MainActor
final class StackGame: NSObject, ObservableObject {
    // MARK: Published HUD state
    @Published private(set) var phase: GamePhase = .ready
    @Published private(set) var score: Int = 0
    @Published private(set) var best: Int = UserDefaults.standard.integer(forKey: "best")
    @Published private(set) var perfectFlash: Int = 0
    @Published private(set) var perfectStreak: Int = 0

    // MARK: Scene
    let scene = SCNScene()
    let cameraNode = SCNNode()
    private let cameraTarget = SCNNode()

    // MARK: Tuning constants
    private let blockHeight: Float = 2.0
    private let baseSize: Float = 10.0
    private let moveAmount: Float = 12.0
    private let cameraOffset = SCNVector3(45, 38, 45)

    // Movement speed (units/sec): snappy from the start, ramps up, then caps.
    private let baseBlockSpeed: Float = 13.0
    private let speedRamp: Float = 0.4
    private let maxBlockSpeed: Float = 36.0

    // Perfect-combo growth (Ketchapp-style): after a short streak, the block
    // starts widening again, giving more room.
    private let perfectGrowthStartStreak = 3
    private let perfectGrowthStep: Float = 0.8

    // MARK: Game state
    private var blocks: [TowerBlock] = []
    private var colorOffset = Double.random(in: 0...100)

    private let impactLight = UIImpactFeedbackGenerator(style: .light)
    private let impactRigid = UIImpactFeedbackGenerator(style: .rigid)
    private let notify = UINotificationFeedbackGenerator()

    override init() {
        super.init()
        setupScene()
        resetToReady()
    }

    // MARK: - Scene setup

    private func setupScene() {
        scene.background.contents = UIColor(red: 0.816, green: 0.796, blue: 0.780, alpha: 1)

        let camera = SCNCamera()
        camera.usesOrthographicProjection = true
        camera.orthographicScale = 21
        camera.zNear = -100
        camera.zFar = 1000
        cameraNode.camera = camera
        let look = SCNLookAtConstraint(target: cameraTarget)
        look.isGimbalLockEnabled = true
        cameraNode.constraints = [look]
        scene.rootNode.addChildNode(cameraTarget)
        scene.rootNode.addChildNode(cameraNode)

        let directional = SCNNode()
        directional.light = SCNLight()
        directional.light?.type = .directional
        directional.light?.intensity = 700
        directional.light?.castsShadow = false
        directional.eulerAngles = SCNVector3(-Float.pi / 3.2, Float.pi / 5, 0)
        scene.rootNode.addChildNode(directional)

        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.intensity = 650
        scene.rootNode.addChildNode(ambient)
    }

    private func setCamera(toY y: Float, animated: Bool = true) {
        SCNTransaction.begin()
        SCNTransaction.animationDuration = animated ? 0.4 : 0
        cameraTarget.position = SCNVector3(0, y, 0)
        cameraNode.position = SCNVector3(cameraOffset.x, y + cameraOffset.y, cameraOffset.z)
        SCNTransaction.commit()
    }

    // MARK: - Lifecycle

    private func clearTower() {
        for block in blocks { block.node.removeFromParentNode() }
        scene.rootNode.childNodes
            .filter { $0.name == "chopped" || $0.name == "missed" }
            .forEach { $0.removeFromParentNode() }
        blocks.removeAll()
    }

    private func resetToReady() {
        clearTower()
        colorOffset = Double.random(in: 0...100)
        score = 0
        perfectStreak = 0
        addBlock(target: nil)            // base block (index 1, stopped)
        setCamera(toY: blockHeight, animated: false)
        phase = .ready
    }

    func primaryAction() {
        switch phase {
        case .ready: startGame()
        case .playing: placeActiveBlock()
        case .ended: resetToReady()
        }
    }

    private func startGame() {
        phase = .playing
        score = 0
        addBlock(target: blocks.last)    // first moving block
    }

    // MARK: - Block spawning

    @discardableResult
    private func addBlock(target: TowerBlock?) -> TowerBlock {
        let index = (target?.index ?? 0) + 1
        let plane: TowerBlock.Axis = index % 2 == 1 ? .x : .z
        let width = target?.width ?? baseSize
        let depth = target?.depth ?? baseSize
        let isActive = index > 1
        let speed = min(maxBlockSpeed, baseBlockSpeed + Float(index) * speedRamp)

        let y = blockHeight * Float(index)
        var center = SCNVector3(target?.center.x ?? 0, y, target?.center.z ?? 0)

        let block = TowerBlock(index: index, width: width, depth: depth, height: blockHeight,
                               center: center, plane: plane,
                               color: color(forIndex: index), isActive: isActive, speed: speed)
        scene.rootNode.addChildNode(block.node)
        blocks.append(block)

        if isActive {
            // Start fully to one side and oscillate across [-moveAmount, +moveAmount].
            let startNegative = Bool.random()
            let start = startNegative ? -moveAmount : moveAmount
            let end = -start
            if plane == .x { center.x = start } else { center.z = start }
            block.center = center
            block.node.position = center
            startOscillation(block, from: start, to: end)
            setCamera(toY: Float(index - 1) * blockHeight)
        }
        return block
    }

    private func startOscillation(_ block: TowerBlock, from: Float, to: Float) {
        let distance = abs(to - from)
        let duration = TimeInterval(distance / max(block.speed, 1))
        var p1 = block.node.position
        var p2 = block.node.position
        if block.plane == .x { p1.x = to; p2.x = from } else { p1.z = to; p2.z = from }
        let go = SCNAction.move(to: p1, duration: duration)
        go.timingMode = .linear
        let back = SCNAction.move(to: p2, duration: duration)
        back.timingMode = .linear
        block.node.runAction(.repeatForever(.sequence([go, back])), forKey: "slide")
    }

    // MARK: - Placement

    private func placeActiveBlock() {
        guard let block = blocks.last, block.isActive,
              blocks.count >= 2 else { return }
        let target = blocks[blocks.count - 2]

        // Read the live, animated position then freeze the node.
        let live = block.node.presentation.position
        block.node.removeAction(forKey: "slide")
        block.node.position = live
        block.center = live
        block.isActive = false

        let axisIsX = block.plane == .x
        let selfCenter = axisIsX ? live.x : live.z
        let targetCenter = axisIsX ? target.center.x : target.center.z
        let selfW = block.workingDimension
        let targetW = target.workingDimension

        let newMin = max(selfCenter - selfW / 2, targetCenter - targetW / 2)
        let newMax = min(selfCenter + selfW / 2, targetCenter + targetW / 2)
        let overlap = newMax - newMin

        if overlap <= 0 {
            // Total miss: the block tumbles off and the game ends.
            animateMiss(block, towardPositive: selfCenter >= targetCenter)
            blocks.removeLast()
            endGame()
            return
        }

        let dx = selfCenter - targetCenter
        let perfectThreshold = max(0.35, targetW * 0.06)

        if abs(dx) <= perfectThreshold {
            // Perfect placement: snap fully onto the block below.
            snap(block, to: target)
            perfectStreak += 1

            // After a short streak, the block grows back (more room to play).
            if perfectStreak >= perfectGrowthStartStreak {
                block.workingDimension = min(baseSize, block.workingDimension + perfectGrowthStep)
                updateGeometry(of: block)
                block.node.position = block.center
            }

            score += 1
            perfectFlash &+= 1
            impactRigid.impactOccurred()
            AudioManager.shared.playPerfect(streak: perfectStreak)
            playPerfectEffect(on: block, streak: perfectStreak)
            addBlock(target: block)
            return
        }

        // A normal placement breaks the perfect streak.
        perfectStreak = 0

        // Partial overlap: keep the overlap, slice off the overhang.
        let newCenterOnPlane = (newMin + newMax) / 2
        let choppedWidth = block.workingDimension - overlap
        let towardPositive = dx > 0
        let choppedCenterOnPlane = towardPositive
            ? newMax + choppedWidth / 2
            : newMin - choppedWidth / 2

        block.workingDimension = overlap
        var newCenter = block.center
        if axisIsX { newCenter.x = newCenterOnPlane } else { newCenter.z = newCenterOnPlane }
        block.center = newCenter
        updateGeometry(of: block)
        block.node.position = newCenter

        spawnChopped(from: block, choppedWidth: choppedWidth,
                     centerOnPlane: choppedCenterOnPlane, towardPositive: towardPositive)

        score += 1
        impactLight.impactOccurred()
        AudioManager.shared.playPlace()
        addBlock(target: block)
    }

    // MARK: - Perfect-placement effect

    /// A white outline that ripples outward from the block's top edge, plus a
    /// brief emissive flash on the block. Both scale up with the streak.
    private func playPerfectEffect(on block: TowerBlock, streak: Int) {
        let ring = makeRing(width: block.width, depth: block.depth)
        block.node.addChildNode(ring)
        let scaleEnd = 1.35 + Float(min(streak, 12)) * 0.07
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.45
        SCNTransaction.completionBlock = { ring.removeFromParentNode() }
        ring.scale = SCNVector3(scaleEnd, 1, scaleEnd)
        ring.opacity = 0
        SCNTransaction.commit()

        guard let material = block.node.geometry?.firstMaterial else { return }
        material.emission.contents = UIColor.white
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.4
        material.emission.contents = UIColor.black
        SCNTransaction.commit()
    }

    private func makeRing(width: Float, depth: Float) -> SCNNode {
        let group = SCNNode()
        let thickness: Float = 0.28
        let yTop = blockHeight / 2 + 0.03

        func bar(_ w: Float, _ d: Float, x: Float, z: Float) -> SCNNode {
            let box = SCNBox(width: CGFloat(w), height: CGFloat(thickness),
                             length: CGFloat(d), chamferRadius: 0)
            let mat = SCNMaterial()
            mat.diffuse.contents = UIColor.white
            mat.emission.contents = UIColor.white
            mat.lightingModel = .constant
            box.firstMaterial = mat
            let node = SCNNode(geometry: box)
            node.position = SCNVector3(x, yTop, z)
            return node
        }

        group.addChildNode(bar(width, thickness, x: 0, z: depth / 2))
        group.addChildNode(bar(width, thickness, x: 0, z: -depth / 2))
        group.addChildNode(bar(thickness, depth, x: width / 2, z: 0))
        group.addChildNode(bar(thickness, depth, x: -width / 2, z: 0))
        group.opacity = 0.95
        return group
    }

    private func snap(_ block: TowerBlock, to target: TowerBlock) {
        block.width = target.width
        block.depth = target.depth
        block.center = SCNVector3(target.center.x, block.center.y, target.center.z)
        updateGeometry(of: block)
        block.node.position = block.center
    }

    private func updateGeometry(of block: TowerBlock) {
        guard let box = block.node.geometry as? SCNBox else { return }
        box.width = CGFloat(block.width)
        box.length = CGFloat(block.depth)
    }

    private func spawnChopped(from block: TowerBlock, choppedWidth: Float,
                              centerOnPlane: Float, towardPositive: Bool) {
        let axisIsX = block.plane == .x
        let w = axisIsX ? choppedWidth : block.width
        let d = axisIsX ? block.depth : choppedWidth
        let box = SCNBox(width: CGFloat(w), height: CGFloat(blockHeight),
                         length: CGFloat(d), chamferRadius: 0.06)
        let mat = SCNMaterial()
        mat.diffuse.contents = block.color
        mat.lightingModel = .lambert
        box.firstMaterial = mat
        let node = SCNNode(geometry: box)
        node.name = "chopped"
        var pos = block.center
        if axisIsX { pos.x = centerOnPlane } else { pos.z = centerOnPlane }
        node.position = pos
        scene.rootNode.addChildNode(node)

        let dir: Float = towardPositive ? 1 : -1
        let drift = SCNVector3(axisIsX ? dir * 8 : 0, -30, axisIsX ? 0 : dir * 8)
        let fall = SCNAction.move(by: drift, duration: 1.0)
        fall.timingMode = .easeIn
        let spin = SCNAction.rotateBy(x: CGFloat(axisIsX ? 0 : dir * 3),
                                      y: 0,
                                      z: CGFloat(axisIsX ? -dir * 3 : 0),
                                      duration: 1.0)
        let fade = SCNAction.fadeOut(duration: 1.0)
        node.runAction(.sequence([.group([fall, spin, fade]), .removeFromParentNode()]))
    }

    private func animateMiss(_ block: TowerBlock, towardPositive: Bool) {
        block.node.name = "missed"
        let axisIsX = block.plane == .x
        let dir: Float = towardPositive ? 1 : -1
        let drift = SCNVector3(axisIsX ? dir * 6 : 0, -40, axisIsX ? 0 : dir * 6)
        let fall = SCNAction.move(by: drift, duration: 1.2)
        fall.timingMode = .easeIn
        let spin = SCNAction.rotateBy(x: CGFloat(axisIsX ? 0 : dir * 2),
                                      y: 0, z: CGFloat(axisIsX ? -dir * 2 : 0), duration: 1.2)
        let fade = SCNAction.fadeOut(duration: 1.2)
        block.node.runAction(.sequence([.group([fall, spin, fade]), .removeFromParentNode()]))
    }

    private func endGame() {
        phase = .ended
        perfectStreak = 0
        notify.notificationOccurred(.error)
        AudioManager.shared.playGameOver()
        if score > best {
            best = score
            UserDefaults.standard.set(best, forKey: "best")
        }
    }

    // MARK: - Color

    private func color(forIndex index: Int) -> UIColor {
        if index <= 1 {
            return UIColor(red: 0.20, green: 0.20, blue: 0.27, alpha: 1)
        }
        let offset = Double(index) + colorOffset
        let r = sin(0.3 * offset) * 55 + 200
        let g = sin(0.3 * offset + 2) * 55 + 200
        let b = sin(0.3 * offset + 4) * 55 + 200
        return UIColor(red: r / 255, green: g / 255, blue: b / 255, alpha: 1)
    }
}
