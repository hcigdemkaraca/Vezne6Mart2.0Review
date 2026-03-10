//
//  SuccessScene.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 19.02.2026.
//

import SpriteKit
import UIKit

/// Reward animation scene shown when user cancels an impulse purchase.
final class SuccessScene: SKScene {

    private var hasStarted = false
    private var centerPoint: CGPoint { CGPoint(x: size.width / 2, y: size.height / 2 + 6) }

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        scaleMode = .resizeFill
        guard !hasStarted else { return }
        hasStarted = true
        buildPremiumStage()
    }

    private func buildPremiumStage() {
        addChild(makeSoftBackgroundAura())
        addChild(makeCenterMedal())
        addChild(makeOrbitingRing())
        addChild(makeSideSparkJets())
        addChild(makeRisingCoinsEmitter())
        addChild(makeSparkleBurstEmitter())
    }

    private func makeSoftBackgroundAura() -> SKNode {
        let aura = SKShapeNode(circleOfRadius: 86)
        aura.position = centerPoint
        aura.fillColor = UIColor.systemCyan.withAlphaComponent(0.12)
        aura.strokeColor = .clear
        aura.glowWidth = 28

        let breathe = SKAction.sequence([
            .group([.scale(to: 1.08, duration: 1.1), .fadeAlpha(to: 0.6, duration: 1.1)]),
            .group([.scale(to: 0.94, duration: 1.1), .fadeAlpha(to: 1.0, duration: 1.1)])
        ])
        aura.run(.repeatForever(breathe))
        return aura
    }

    private func makeCenterMedal() -> SKNode {
        let root = SKNode()
        root.position = centerPoint

        let outer = SKShapeNode(circleOfRadius: 52)
        outer.fillColor = UIColor.white.withAlphaComponent(0.06)
        outer.strokeColor = UIColor.white.withAlphaComponent(0.22)
        outer.lineWidth = 1.2
        outer.glowWidth = 8
        root.addChild(outer)

        let medal = SKShapeNode(circleOfRadius: 36)
        medal.fillColor = UIColor.systemBlue.withAlphaComponent(0.42)
        medal.strokeColor = UIColor.systemCyan.withAlphaComponent(0.95)
        medal.lineWidth = 2.2
        medal.glowWidth = 12
        root.addChild(medal)

        if let img = UIImage(systemName: "rosette")?.withTintColor(.white, renderingMode: .alwaysOriginal) {
            let icon = SKSpriteNode(texture: SKTexture(image: img))
            icon.size = CGSize(width: 30, height: 30)
            root.addChild(icon)
        }

        let pulse = SKAction.sequence([
            .group([.scale(to: 1.07, duration: 0.52), .fadeAlpha(to: 0.88, duration: 0.52)]),
            .group([.scale(to: 1.0, duration: 0.52), .fadeAlpha(to: 1.0, duration: 0.52)])
        ])
        root.run(.repeatForever(pulse))
        return root
    }

    private func makeOrbitingRing() -> SKNode {
        let orbit = SKShapeNode(circleOfRadius: 64)
        orbit.position = centerPoint
        orbit.strokeColor = UIColor.systemTeal.withAlphaComponent(0.42)
        orbit.lineWidth = 1.6
        orbit.glowWidth = 6
        orbit.fillColor = .clear

        let rotate = SKAction.rotate(byAngle: .pi * 2, duration: 7.5)
        orbit.run(.repeatForever(rotate))

        let satellite = SKShapeNode(circleOfRadius: 4)
        satellite.fillColor = UIColor.systemYellow
        satellite.strokeColor = .clear
        satellite.position = CGPoint(x: 64, y: 0)
        satellite.glowWidth = 6
        orbit.addChild(satellite)

        return orbit
    }

    private func makeSideSparkJets() -> SKNode {
        let root = SKNode()

        let left = makeDirectionalEmitter(angle: .pi / 8)
        left.position = CGPoint(x: centerPoint.x - 94, y: centerPoint.y - 10)
        root.addChild(left)

        let right = makeDirectionalEmitter(angle: .pi - (.pi / 8))
        right.position = CGPoint(x: centerPoint.x + 94, y: centerPoint.y - 10)
        root.addChild(right)

        return root
    }

    private func makeDirectionalEmitter(angle: CGFloat) -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = SKTexture(image: particleImage(color: .white, size: 5))
        emitter.particleBirthRate = 10
        emitter.particleLifetime = 1.0
        emitter.particleLifetimeRange = 0.3
        emitter.particleSpeed = 90
        emitter.particleSpeedRange = 35
        emitter.particleAlpha = 0.9
        emitter.particleAlphaSpeed = -0.9
        emitter.particleScale = 0.2
        emitter.particleScaleRange = 0.15
        emitter.emissionAngle = angle
        emitter.emissionAngleRange = .pi / 8
        emitter.yAcceleration = -22
        emitter.xAcceleration = 0
        emitter.particleColorBlendFactor = 1.0
        emitter.particleColorSequence = makeColorSequence()
        emitter.zPosition = 16
        return emitter
    }

    private func makeRisingCoinsEmitter() -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.position = CGPoint(x: centerPoint.x, y: centerPoint.y - 70)
        emitter.particleTexture = SKTexture(image: coinParticleImage(size: 8))
        emitter.particleBirthRate = 12
        emitter.particleLifetime = 2.1
        emitter.particleLifetimeRange = 0.6
        emitter.particleSpeed = 42
        emitter.particleSpeedRange = 28
        emitter.particleAlpha = 0.75
        emitter.particleAlphaSpeed = -0.35
        emitter.particleScale = 0.34
        emitter.particleScaleRange = 0.16
        emitter.emissionAngle = .pi / 2
        emitter.emissionAngleRange = .pi / 6
        emitter.yAcceleration = 22
        emitter.xAcceleration = 0
        emitter.particlePositionRange = CGVector(dx: 90, dy: 12)
        emitter.zPosition = 10
        return emitter
    }

    private func makeSparkleBurstEmitter() -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.position = centerPoint
        emitter.particleTexture = SKTexture(image: particleImage(color: .systemCyan, size: 7))
        emitter.particleBirthRate = 34
        emitter.particleLifetime = 0.9
        emitter.particleLifetimeRange = 0.25
        emitter.particleSpeed = 78
        emitter.particleSpeedRange = 44
        emitter.particleAlpha = 0.85
        emitter.particleAlphaSpeed = -1.0
        emitter.particleScale = 0.25
        emitter.particleScaleRange = 0.2
        emitter.emissionAngleRange = .pi * 2
        emitter.particleColorBlendFactor = 1.0
        emitter.particleColorSequence = makeColorSequence()
        emitter.zPosition = 24
        return emitter
    }

    private func makeColorSequence() -> SKKeyframeSequence {
        SKKeyframeSequence(
            keyframeValues: [
                UIColor.systemYellow,
                UIColor.systemCyan,
                UIColor.systemMint,
                UIColor.systemPink,
                UIColor.systemTeal
            ],
            times: [0.0, 0.25, 0.5, 0.75, 1.0]
        )
    }

    private func particleImage(color: UIColor, size: CGFloat) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        return renderer.image { ctx in
            let rect = CGRect(origin: .zero, size: CGSize(width: size, height: size))
            ctx.cgContext.setFillColor(color.cgColor)
            ctx.cgContext.fillEllipse(in: rect)
        }
    }

    private func coinParticleImage(size: CGFloat) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        return renderer.image { ctx in
            let rect = CGRect(origin: .zero, size: CGSize(width: size, height: size))
            ctx.cgContext.setFillColor(UIColor.systemYellow.withAlphaComponent(0.95).cgColor)
            ctx.cgContext.fillEllipse(in: rect)
            ctx.cgContext.setStrokeColor(UIColor.white.withAlphaComponent(0.35).cgColor)
            ctx.cgContext.setLineWidth(0.8)
            ctx.cgContext.strokeEllipse(in: rect.insetBy(dx: 0.8, dy: 0.8))
        }
    }
}
