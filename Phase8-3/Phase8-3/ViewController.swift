//
//  ViewController.swift
//  Phase8-3
//
//  Created by Damir Stojanov on 30.11.2026..
//

import UIKit

class ViewController: UIViewController {

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Login App"
        label.font = .systemFont(ofSize: 25, weight: .bold)

        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    lazy var userInput: UITextField = {
        let input = UITextField()
        input.borderStyle = .roundedRect
        input.placeholder = "User e-mail address..."

        input.keyboardType = .emailAddress
        input.textContentType = .emailAddress
        input.autocapitalizationType = .none
        input.autocorrectionType = .no

        input.addAction(UIAction { [weak self] _ in
            self?.validateEmail()
        }, for: .editingDidEndOnExit)

        input.translatesAutoresizingMaskIntoConstraints = false
        return input
    }()

    lazy var emailErrorLabel: UILabel = {
        let label = UILabel()
        label.text = "e-mail address invalid..."
        label.textColor = .systemRed
        label.font = .preferredFont(forTextStyle: .footnote)
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
        label.isHidden = true
        return label
    }()

    lazy var passwordInput: UITextField = {
        let input = UITextField()
        input.borderStyle = .roundedRect
        input.placeholder = "Password..."
        input.isSecureTextEntry = true

        let toggle = UIButton(configuration: .plain())
        toggle.configuration?.image = UIImage(systemName: "eye")
        toggle.addAction(UIAction { [weak self] _ in
            input.isSecureTextEntry.toggle()
            let hidden = input.isSecureTextEntry
            toggle.configuration?.image = UIImage(systemName: hidden ? "eye" : "eye.slash")
        }, for: .touchUpInside)

        input.rightView = toggle
        input.rightViewMode = .always

        input.translatesAutoresizingMaskIntoConstraints = false
        return input
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.

        view.backgroundColor = .systemBackground

        let stack = UIStackView(arrangedSubviews: [userInput, emailErrorLabel, passwordInput])
        stack.axis = .vertical
        stack.spacing = 10
        stack.setCustomSpacing(4, after: userInput)
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(titleLabel)
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            stack.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 15),
            stack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor)
        ])
    }

    private func validateEmail() {
        let text = userInput.text ?? ""
        let isValid = text.wholeMatch(of: /[^@\s]+@[^@\s]+\.[^@\s]+/) != nil

        emailErrorLabel.isHidden = text.isEmpty || isValid
    }
}

