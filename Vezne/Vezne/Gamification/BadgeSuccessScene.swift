//
//  BadgeSuccessScene.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 03.03.2026.
//

import SpriteKit
import UIKit

/// Cinematic reward animation with 3 phases:
/// anticipation -> impact burst -> premium reward loop.
final class BadgeSuccessScene: SKScene {

    private var hasBuilt = false
    private let centerNode = SKNode()

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        scaleMode = .resizeFill
        guard !hasBuilt else { return }
        hasBuilt = true
        buildStage()
        playRevealSequence()
        runRandomSparkleLoop()
    }

    private var c: CGPoint { CGPoint(x: size.width / 2, y: size.height / 2 + 2) }

    private func buildStage() {
        addChild(softBackgroundAura())

        centerNode.position = c
        addChild(centerNode)

        centerNode.addChild(coreBadge())
        centerNode.addChild(orbitRing(radius: 56, width: 2.2, alpha: 0.92, duration: 5.4, clockwise: true))
        centerNode.addChild(orbitRing(radius: 74, width: 1.4, alpha: 0.56, duration: 8.2, clockwise: false))
        centerNode.addChild(satellite(radius: 74))

        addChild(ambientDustEmitter())
    }

    private func playRevealSequence() {
        // Phase 1: Anticipation
        centerNode.setScale(0.84)
        centerNode.alpha = 0.0
        centerNode.run(
            .group([
                .fadeIn(withDuration: 0.24),
                .scale(to: 1.04, duration: 0.24)
            ])
        )

        // Phase 2: Impact
        run(.sequence([
            .wait(forDuration: 0.24),
            .run { [weak self] in
                self?.triggerImpactFlash()
                self?.spawnShockwave()
                self?.triggerBurstCluster()
            },
            .wait(forDuration: 0.10),
            .run { [weak self] in
                self?.centerNode.run(.scale(to: 1.0, duration: 0.28))
            }
        ]))

        // Phase 3: Reward Loop
        centerNode.run(.repeatForever(.sequence([
            .group([.scale(to: 1.045, duration: 0.78), .fadeAlpha(to: 0.94, duration: 0.78)]),
            .group([.scale(to: 1.0, duration: 0.78), .fadeAlpha(to: 1.0, duration: 0.78)])
        ])))
        centerNode.run(.repeatForever(.rotate(byAngle: .pi * 2, duration: 26)))
    }

    private func coreBadge() -> SKNode {
        let root = SKNode()

        let outer = SKShapeNode(circleOfRadius: 34)
        outer.fillColor = UIColor.systemBlue.withAlphaComponent(0.30)
        outer.strokeColor = UIColor.systemCyan.withAlphaComponent(0.95)
        outer.lineWidth = 2.2
        outer.glowWidth = 14
        root.addChild(outer)

        let inner = SKShapeNode(circleOfRadius: 24)
        inner.fillColor = UIColor.systemIndigo.withAlphaComponent(0.48)
        inner.strokeColor = UIColor.white.withAlphaComponent(0.36)
        inner.lineWidth = 1.0
        inner.glowWidth = 8
        root.addChild(inner)

        if let image = UIImage(systemName: "checkmark.seal.fill")?.withTintColor(.white, renderingMode: .alwaysOriginal) {
            let icon = SKSpriteNode(texture: SKTexture(image: image))
            icon.size = CGSize(width: 28, height: 28)
            icon.zPosition = 2
            root.addChild(icon)
        }

        return root
    }

    private func orbitRing(radius: CGFloat, width: CGFloat, alpha: CGFloat, duration: TimeInterval, clockwise: Bool) -> SKNode {
        let node = SKShapeNode(circleOfRadius: radius)
        node.fillColor = .clear
        node.strokeColor = UIColor.systemCyan.withAlphaComponent(alpha)
        node.lineWidth = width
        node.glowWidth = 10
        node.zPosition = -1
        let angle: CGFloat = clockwise ? .pi * 2 : -.pi * 2
        node.run(.repeatForever(.rotate(byAngle: angle, duration: duration)))
        node.run(.repeatForever(.sequence([
            .fadeAlpha(to: alpha * 0.52, duration: 0.9),
            .fadeAlpha(to: alpha, duration: 0.9)
        ])))
        return node
    }

    private func satellite(radius: CGFloat) -> SKNode {
        let pivot = SKNode()
        let dot = SKShapeNode(circleOfRadius: 3.2)
        dot.position = CGPoint(x: radius, y: 0)
        dot.fillColor = UIColor.systemYellow
        dot.strokeColor = UIColor.white.withAlphaComponent(0.65)
        dot.lineWidth = 0.8
        dot.glowWidth = 8
        pivot.addChild(dot)
        pivot.run(.repeatForever(.rotate(byAngle: .pi * 2, duration: 3.9)))
        return pivot
    }

    private func softBackgroundAura() -> SKNode {
        let aura = SKShapeNode(circleOfRadius: 108)
        aura.position = c
        aura.fillColor = UIColor.systemTeal.withAlphaComponent(0.08)
        aura.strokeColor = .clear
        aura.glowWidth = 34
        aura.zPosition = -10
        aura.run(.repeatForever(.sequence([
            .group([.scale(to: 1.08, duration: 1.0), .fadeAlpha(to: 0.50, duration: 1.0)]),
            .group([.scale(to: 0.94, duration: 1.0), .fadeAlpha(to: 0.95, duration: 1.0)])
        ])))
        return aura
    }

    private func triggerImpactFlash() {
        let flash = SKShapeNode(circleOfRadius: 12)
        flash.position = c
        flash.fillColor = UIColor.white.withAlphaComponent(0.92)
        flash.strokeColor = .clear
        flash.glowWidth = 24
        flash.zPosition = 60
        addChild(flash)

        let expand = SKAction.group([
            .scale(to: 12.0, duration: 0.18),
            .fadeOut(withDuration: 0.18)
        ])
        expand.timingMode = .easeOut
        flash.run(.sequence([expand, .removeFromParent()]))
    }

    private func spawnShockwave() {
        let wave = SKShapeNode(circleOfRadius: 18)
        wave.position = c
        wave.fillColor = .clear
        wave.strokeColor = UIColor.systemCyan.withAlphaComponent(0.86)
        wave.lineWidth = 3.0
        wave.glowWidth = 12
        wave.zPosition = 50
        addChild(wave)

        let action = SKAction.group([
            .scale(to: 6.8, duration: 0.55),
            .fadeOut(withDuration: 0.55)
        ])
        action.timingMode = .easeOut
        wave.run(.sequence([action, .removeFromParent()]))
    }

    /// Peak celebration cluster with layered emitters.
    private func triggerBurstCluster() {
        addChild(burstEmitter(color: .systemYellow, size: 9, speed: 180, count: 220, alpha: 0.95, z: 44))
        addChild(burstEmitter(color: .white, size: 6, speed: 145, count: 140, alpha: 0.82, z: 43))
        addChild(coinRiseEmitter())
    }

    private func burstEmitter(color: UIColor, size: CGFloat, speed: CGFloat, count: Int, alpha: CGFloat, z: CGFloat) -> SKEmitterNode {
        let e = SKEmitterNode()
        e.position = c
        e.particleTexture = SKTexture(image: particle(color: color, size: size))
        e.particleBirthRate = 640
        e.numParticlesToEmit = count
        e.particleLifetime = 0.9
        e.particleLifetimeRange = 0.35
        e.particleSpeed = speed
        e.particleSpeedRange = speed * 0.58
        e.emissionAngleRange = .pi * 2
        e.particleScale = 0.36
        e.particleScaleRange = 0.22
        e.particleScaleSpeed = -0.22
        e.particleAlpha = alpha
        e.particleAlphaSpeed = -1.05
        e.particleColor = color
        e.particleColorBlendFactor = 1
        e.zPosition = z
        e.run(.sequence([.wait(forDuration: 1.4), .removeFromParent()]))
        return e
    }

    private func coinRiseEmitter() -> SKEmitterNode {
        let e = SKEmitterNode()
        e.position = CGPoint(x: c.x, y: c.y - 14)
        e.particleTexture = SKTexture(image: coinParticle(size: 9))
        e.particleBirthRate = 160
        e.numParticlesToEmit = 72
        e.particleLifetime = 1.25
        e.particleLifetimeRange = 0.3
        e.emissionAngle = .pi / 2
        e.emissionAngleRange = .pi / 3.2
        e.particleSpeed = 118
        e.particleSpeedRange = 45
        e.particleScale = 0.55
        e.particleScaleRange = 0.20
        e.particleScaleSpeed = -0.06
        e.particleAlpha = 0.92
        e.particleAlphaSpeed = -0.74
        e.particleColor = .systemYellow
        e.particleColorBlendFactor = 1
        e.xAcceleration = 8
        e.zPosition = 42
        e.run(.sequence([.wait(forDuration: 1.8), .removeFromParent()]))
        return e
    }

    private func ambientDustEmitter() -> SKEmitterNode {
        let e = SKEmitterNode()
        e.position = c
        e.particleTexture = SKTexture(image: particle(color: .white, size: 4))
        e.particleBirthRate = 24
        e.particleLifetime = 2.8
        e.particleLifetimeRange = 1.0
        e.particleSpeed = 24
        e.particleSpeedRange = 18
        e.emissionAngleRange = .pi * 2
        e.particleScale = 0.2
        e.particleScaleRange = 0.14
        e.particleAlpha = 0.16
        e.particleAlphaSpeed = -0.05
        e.particleColor = .systemTeal
        e.particleColorBlendFactor = 1
        e.zPosition = -5
        return e
    }

    private func runRandomSparkleLoop() {
        let wait = Double.random(in: 0.35...0.90)
        run(.sequence([
            .wait(forDuration: wait),
            .run { [weak self] in
                self?.emitSparkPulse()
                self?.runRandomSparkleLoop()
            }
        ]), withKey: "sparkLoop")
    }

    private func emitSparkPulse() {
        let e = SKEmitterNode()
        e.position = c
        e.particleTexture = SKTexture(image: particle(color: .white, size: 5))
        e.particleBirthRate = 120
        e.numParticlesToEmit = 44
        e.particleLifetime = 0.82
        e.particleLifetimeRange = 0.2
        e.particleSpeed = 94
        e.particleSpeedRange = 52
        e.emissionAngleRange = .pi * 2
        e.particleScale = 0.28
        e.particleScaleRange = 0.14
        e.particleAlpha = 0.85
        e.particleAlphaSpeed = -0.95
        e.particleColorBlendFactor = 1
        e.particleColor = .systemCyan
        e.zPosition = 38
        addChild(e)
        e.run(.sequence([.wait(forDuration: 1.0), .removeFromParent()]))
    }

    private func particle(color: UIColor, size: CGFloat) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        return renderer.image { ctx in
            let rect = CGRect(origin: .zero, size: CGSize(width: size, height: size))
            ctx.cgContext.setFillColor(color.cgColor)
            ctx.cgContext.fillEllipse(in: rect)
        }
    }

    private func coinParticle(size: CGFloat) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        return renderer.image { ctx in
            let rect = CGRect(origin: .zero, size: CGSize(width: size, height: size))
            ctx.cgContext.setFillColor(UIColor.systemYellow.cgColor)
            ctx.cgContext.fillEllipse(in: rect)
            ctx.cgContext.setStrokeColor(UIColor.white.withAlphaComponent(0.75).cgColor)
            ctx.cgContext.setLineWidth(0.8)
            ctx.cgContext.strokeEllipse(in: rect.insetBy(dx: 0.7, dy: 0.7))
        }
    }
}
