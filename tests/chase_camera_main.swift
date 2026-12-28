import Foundation

@main struct CameraTests {
    static func main() {
        var camera = ChaseCamera()
        let car = SIMD3<Float>(0, 0, 0)
        camera.snap(car: car, heading: 0)
        precondition(abs(camera.position.z - 0.75) < 0.0001)
        camera.follow(car: car, heading: .pi / 2, dt: 1 / 60)
        precondition(camera.position.z > 0.6 && camera.position.x < -0.07)
        for _ in 0..<120 { camera.follow(car: car, heading: .pi / 2, dt: 1 / 60) }
        precondition(abs(camera.position.x + 0.75) < 0.001 && abs(camera.position.z) < 0.001)
        camera.snap(car: SIMD3<Float>(10, 2, 4), heading: 0)
        precondition(abs(camera.position.x - 10) < 0.001 && abs(camera.position.z - 4.75) < 0.001)
        camera.snap(car: car, heading: 0)
        // Reproduce camera lag as the car moves across its old position while
        // gaining altitude, including a rapid turn through the camera.
        for i in 1...180 {
            let t = Float(i) / 60
            let movingCar = SIMD3<Float>(0, t, t * 1.5)
            camera.follow(car: movingCar, heading: .pi, dt: 1 / 60)
            let dx = camera.position.x - movingCar.x, dz = camera.position.z - movingCar.z
            precondition(camera.position.y >= movingCar.y + ChaseCamera.minimumHeight - 0.0001)
            precondition(sqrt(dx*dx + dz*dz) >= ChaseCamera.minimumDistance - 0.0001)
        }
        print("camera snap, lag, reset and turn/fall clearance checks passed")
    }
}
