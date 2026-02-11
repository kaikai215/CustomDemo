//
//  SelectableButton.swift
//  CustomDemo
//
//  Created by kai on 2025/12/17.
//

import UIKit

@IBDesignable
final class SelectableButton: UIButton {

    // MARK: - Public
    var onTap: ((SelectableButton) -> Void)?

    @IBInspectable var normalBorderColor: UIColor = .lightGray { didSet { updateStyle() } }
    @IBInspectable var selectedFillColor: UIColor = .systemOrange.withAlphaComponent(0.9) { didSet { updateStyle() } }

    override var isSelected: Bool {
        didSet {
            guard isSelected != oldValue else { return }
            updateStyle()
        }
    }

    // MARK: - Private
    private var didSetup = false

    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    override func prepareForInterfaceBuilder() {
        super.prepareForInterfaceBuilder()
        commonInit()
    }

    // MARK: - Setup
    private func commonInit() {
        guard !didSetup else { return }
        didSetup = true

        layer.cornerRadius = 12
        layer.borderWidth = 1
        clipsToBounds = true
        titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)

        addTarget(self, action: #selector(didTap), for: .touchUpInside)

        setupConfigurationIfNeeded()
        updateStyle()
    }

    private func setupConfigurationIfNeeded() {
        if #available(iOS 15.0, *) {
            var config = UIButton.Configuration.plain()
            config.title = title(for: .normal) 
            config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16)
            config.imagePlacement = .trailing
            config.imagePadding = 12
            config.background = .clear()
            configuration = config
        } else {
            contentEdgeInsets = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
            semanticContentAttribute = .forceRightToLeft
            titleEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 12)
        }
    }

    // MARK: - Actions
    @objc private func didTap() {
        onTap?(self)
    }

    // MARK: - Style
    private func updateStyle() {
        UIView.animate(withDuration: 0.2) {
            self.backgroundColor = self.isSelected ? self.selectedFillColor : .clear
        }

        let titleColor: UIColor = isSelected ? .white : .darkText
        setTitleColor(titleColor, for: .normal)
        tintColor = titleColor
        layer.borderColor = isSelected ? UIColor.clear.cgColor : normalBorderColor.cgColor

        if #available(iOS 15.0, *) {
            var config = configuration ?? UIButton.Configuration.plain()
            config.image = isSelected ? UIImage(systemName: "checkmark") : nil
            configuration = config
        } else {
            setImage(isSelected ? UIImage(systemName: "checkmark") : nil, for: .normal)
        }
    }
}
