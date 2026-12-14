//
//  ViewController+Rotation.swift
//  Phase8-2
//
//  Created by Damir Stojanov on 10.11.2026..
//

import UIKit

extension ViewController {
    /// On tap of button, animate list rotation for 360 degrees:
    @objc func rotateList() {
        print("ViewController - 🔁 ROTATE tapped!")
        /// ROTATION ISSUE when using transform to apply  a rotation with rotationangle of 2pi
        /// RESULT: Nothing happens.
        /// Animations work for all other angles (.pi/2, -.pi/2, .pi/3, etc...).
        ///
        /// Apparently, the rotation always looks at the end state; a rotation of .pi X 2 evalutes that
        /// the view will end up in the zero rotation position, but it already IS AT the zero rotation position,
        /// so the system concludes that there is nothing to do!
        /// Everything up to 180 degrees works fine and rotates clockwise, but anything over 180 degrees
        /// rotates the view conutreclockwise.
        ///
        /// NOTE: The rotiation always looks for the shortest path - rotation angle of .pi X 1.5 rotates
        /// counterclockwise 90 degrees instead of clockwise 270 degrees.
        ///
        /// The system always rotates the view to the correct angle, but it always takes the shortest path!
        ///
        /// There are two predominant solutions:
        /// 1. Express a 360 rotation as a chain of smaller animations, each animations completion handler
        /// initiates the next animation -> 4 90-degree animations in a row with duration 1/4, manually
        /// adjusting the angle, delay and options to try to make it smooth - `animateRotationSequentially(view:)`
        /// RESULT: A clunky animation with clunky code...
//        animateRotationSequentially(view: self.collectionView)
        /// 2. Using *keyframe animations* which let us express stages through which an animation should
        /// pass at particular times.
        /// A keyframe animation allows us to write a 360-degree animation as a sequence of four
        /// 90-degree frames - `animateRotationUsingKeyframe(view:)`
        /// RESULT: A smoother 360 degree animation, with some maths required to achieve it, but requires calculation
        /// for any rotation greater than 180 degrees.
//        animateRotationUsingKeyframe(view: self.collectionView)
        /// 3. Using CABasicAnimation
        /// All UIView animations are a view's layer animations under the hood - the view's layer is it's Core Animation layer,
        /// DEFINITION: an object that manages image-based content and allows performing animations on that content.
        /// A lot of view properties such as `view.backgroundColor` or `view.transform` actually pass through to
        /// the layer, and UIKit just sets the matching layer property.
        /// However, some properties such as `.cornerRadius`, `.borderWidht` only exist on the layer.
        /// A layer does not redraw it's content frame by frame, it draws it once, keeps the result as an image which is
        /// placed on the screen.
        /// When the layer is moved, rotated or faded, the GPU just transforms that existing image.
        /// The content is actually redrawn again only when it's underlying data changes.
        /// The layers form a tree that matches the views, in this case:
        ///
        /// view.layer
        /// | - titleLabel.layer
        /// | - collectionView.layer
        ///     | - cell 1 layer
        ///     | - cell 2 layer
        ///     | - ...
        /// | - rotateButton.layer
        ///
        /// Animating a single layer affects all of it's sublayers too, so spinning collectionView.layer spins all of it's cells too.
        ///
        /// So, we can create a CABasicAnimation to animate the layer directly - `animateRotationUsingCABasicAnimation(view:)`
        animateRotationUsingCABasicAnimation(view: self.threeColumnCollectionView)
    }

    func animateRotationSequentially(view: UIView) {
        UIView.animate(withDuration: 0.5, delay: 0, options: .curveEaseIn) {
            let angle = CGFloat.pi / 2
            view.transform = CGAffineTransform(rotationAngle: angle)
        } completion: { _ in
            UIView.animate(withDuration: 0.5, delay: 0, options: .curveLinear) {
                view.transform = CGAffineTransform(rotationAngle: CGFloat.pi)
            } completion: { _ in
                UIView.animate(withDuration: 0.5, delay: 0, options: .curveLinear) {
                    view.transform = CGAffineTransform(rotationAngle: CGFloat.pi * 3/2)
                } completion: { _ in
                    UIView.animate(withDuration: 0.5, delay: 0, options: .curveEaseOut) {
                        view.transform = CGAffineTransform(rotationAngle: CGFloat.pi * 2)
                    }
                }
            }
        }
    }

    func animateRotationUsingKeyframe(view: UIView) {
        UIView.animateKeyframes(withDuration: 1, delay: 0) {
            for step in 0..<4 {
                UIView.addKeyframe(
                    withRelativeStartTime: 0.25 * Double(step),
                    relativeDuration: 0.25
                ) {
                    let angle = CGFloat.pi / 2 * CGFloat(step + 1)
                    view.transform = CGAffineTransform(rotationAngle: angle)
                }
            }
        }
    }

    func animateRotationUsingCABasicAnimation(view: UIView) {
        // A full turn in radians, needs to be CGFloat:
        let angle = CGFloat.pi * 2
        // Creates the description of an animation - the keypath names the property of the layer
        // to be animated: "transform.rotation.z" means rotating around the axis pointing out of the screen,
        // so a clockwise flat spin.
        // The key path animates the angle as a number (going from 0 to 6.28), not as a transform matrix,
        // so the start and end are different values.
        let spin = CABasicAnimation(keyPath: "transform.rotation.z")
        // Start and end values for the rotation interpolation:
        spin.fromValue = 0
        spin.toValue = angle
        // Duration in seconds:
        spin.duration = 1
        // Attaching a copy of the animation to the view's layer, which starts it on the next frame.
        view.layer.add(spin, forKey: "spin")
    }
}
