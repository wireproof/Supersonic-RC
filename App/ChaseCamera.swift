import Foundation

/// Approximate the original camera's eased follow position (0.1 per update).
struct ChaseCamera {
    private(set) var position: SIMD3<Float> = .zero
    static let minimumHeight: Float = 0.25
    static let minimumDistance: Float = 0.35

    static func target(car: SIMD3<Float>, heading: Float) -> SIMD3<Float> {
        car + SIMD3<Float>(-sin(heading) * 0.75, 0.45, cos(heading) * 0.75)
    }

    mutating func snap(car: SIMD3<Float>, heading: Float) {
        position = Self.target(car: car, heading: heading)
    }

    mutating func follow(car: SIMD3<Float>, heading: Float, dt: Float) {
        guard dt > 0 else { return }
        let blend = 1 - pow(0.9, min(dt, 0.1) * 60)
        position += (Self.target(car: car, heading: heading) - position) * blend
        // Never let the lagging camera cross below or through the target. Those
        // positions make a look-at camera flip or spin during turns and falls.
        position.y = max(position.y, car.y + Self.minimumHeight)
        let dx = position.x - car.x, dz = position.z - car.z
        let distance = sqrt(dx * dx + dz * dz)
        if distance < Self.minimumDistance {
            let direction: SIMD2<Float>
            if distance > 0.0001 { direction = SIMD2<Float>(dx / distance, dz / distance) }
            else { direction = SIMD2<Float>(-sin(heading), cos(heading)) }
            position.x = car.x + direction.x * Self.minimumDistance
            position.z = car.z + direction.y * Self.minimumDistance
        }
    }
}
