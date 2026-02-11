//
//  BaseTextField.swift
//  CustomDemo
//
//  Created by kai on 2025/12/16.
//

import UIKit

@IBDesignable
class BaseTextField: UITextField {

    // MARK: - Appearance (Inspectable)
    @IBInspectable var cornerRadius: CGFloat = 8 { didSet { applyStyle() } }
    @IBInspectable var borderWidth: CGFloat = 1 { didSet { applyStyle() } }
    @IBInspectable var borderColor: UIColor = .lightGray { didSet { applyStyle() } }
    @IBInspectable var focusBorderColor: UIColor = .systemBlue

    @IBInspectable var paddingLeft: CGFloat = 12 { didSet { setNeedsLayout() } }
    @IBInspectable var paddingRight: CGFloat = 12 { didSet { setNeedsLayout() } }

    // MARK: - Input Rules (Inspectable)
    /// 是否只允許數字
    @IBInspectable var digitsOnly: Bool = false
    /// 自動轉大寫
    @IBInspectable var uppercased: Bool = false
    /// 最大長度（0 = 不限制）
    @IBInspectable var maxLength: Int = 0

    // MARK: - Internal
    private var textInset: UIEdgeInsets {
        UIEdgeInsets(top: 0, left: paddingLeft, bottom: 0, right: paddingRight)
    }

    private var didSetupTargets = false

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

    private func commonInit() {
        delegate = self

        // 預設字體 & 背景
        font = UIFont.systemFont(ofSize: 16)
        backgroundColor = .systemBackground

        applyStyle()
        setupTargetsIfNeeded()
    }

    private func setupTargetsIfNeeded() {
        guard !didSetupTargets else { return }
        didSetupTargets = true

        addTarget(self, action: #selector(textDidChange), for: .editingChanged)
        addTarget(self, action: #selector(editingDidBegin), for: .editingDidBegin)
        addTarget(self, action: #selector(editingDidEnd), for: .editingDidEnd)
    }

    private func applyStyle() {
        layer.cornerRadius = cornerRadius
        layer.masksToBounds = cornerRadius > 0
        layer.borderWidth = borderWidth
        layer.borderColor = borderColor.cgColor
    }

    // MARK: - Padding
    override func textRect(forBounds bounds: CGRect) -> CGRect { bounds.inset(by: textInset) }
    override func editingRect(forBounds bounds: CGRect) -> CGRect { bounds.inset(by: textInset) }
    override func placeholderRect(forBounds bounds: CGRect) -> CGRect { bounds.inset(by: textInset) }

    // MARK: - Focus
    @objc private func editingDidBegin() {
        layer.borderColor = focusBorderColor.cgColor
    }

    @objc private func editingDidEnd() {
        layer.borderColor = borderColor.cgColor
    }

    // MARK: - Text Change
    @objc private func textDidChange() {
        guard uppercased else { return }
        let selectedRange = selectedTextRange
        text = text?.uppercased()
        selectedTextRange = selectedRange
    }
}

// MARK: - UITextFieldDelegate
extension BaseTextField: UITextFieldDelegate {

    func textField(_ textField: UITextField,
                   shouldChangeCharactersIn range: NSRange,
                   replacementString string: String) -> Bool {

        // 刪除永遠允許
        if string.isEmpty { return true }

        if digitsOnly, !isDigitsOnly(string) { return false }
        if maxLength > 0, willExceedMaxLength(textField, range: range, replacement: string) { return false }

        return true
    }

    private func isDigitsOnly(_ string: String) -> Bool {
        let allowed = CharacterSet.decimalDigits
        return allowed.isSuperset(of: CharacterSet(charactersIn: string))
    }

    private func willExceedMaxLength(_ textField: UITextField, range: NSRange, replacement: String) -> Bool {
        let current = textField.text ?? ""
        let newString = (current as NSString).replacingCharacters(in: range, with: replacement)
        return newString.count > maxLength
    }
}

