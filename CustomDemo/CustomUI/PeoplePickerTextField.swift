//
//  PeoplePickerTextField.swift
//  CustomDemo
//
//  Created by kai on 2025/12/16.
//

import UIKit

final class PeoplePickerTextField: BaseTextField {

    // MARK: - Public
    /// 外部可監聽人數變更（使用者滑動 picker 時會觸發）
    var onPeopleChanged: ((Int) -> Void)?

    /// 目前選到的人數（對外只讀）
    private(set) var selectedPeople: Int = 0

    // MARK: - Private
    private let pickerView = UIPickerView()
    private let peopleOptions: [Int] = Array(0...10)

    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    // MARK: - Public API
    /// 重設人數（預設不通知 onPeopleChanged，避免連鎖 UI 更新）
    func resetPeople(to value: Int = 0) {
        setPeople(value, notify: false)
    }

    /// 設定人數，可選擇是否通知（有些情境需要強制觸發 UI refresh）
    func setPeople(_ value: Int, notify: Bool) {
        let clamped = clamp(value, min: peopleOptions.first ?? 0, max: peopleOptions.last ?? 0)
        selectedPeople = clamped
        text = "\(clamped) 人"

        if let idx = peopleOptions.firstIndex(of: clamped) {
            pickerView.selectRow(idx, inComponent: 0, animated: false)
        }

        if notify {
            onPeopleChanged?(clamped)
        }
    }

    // MARK: - Setup
    private func setup() {
        inputView = pickerView

        pickerView.dataSource = self
        pickerView.delegate = self

        tintColor = .clear
        if (placeholder ?? "").isEmpty {
            placeholder = "請選擇"
        }

        inputAccessoryView = makeToolbar()

        // 預設顯示 0 人，避免 selectedPeople 是 nil
        setPeople(0, notify: false)
    }

    private func makeToolbar() -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()

        let flex = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done = UIBarButtonItem(title: "完成", style: .done, target: self, action: #selector(doneTapped))

        toolbar.items = [flex, done]
        return toolbar
    }

    // MARK: - Actions
    @objc private func doneTapped() {

        resignFirstResponder()
    }

    // MARK: - Helpers
    private func clamp(_ value: Int, min minValue: Int, max maxValue: Int) -> Int {
        Swift.min(Swift.max(value, minValue), maxValue)
    }
}

// MARK: - UIPickerViewDataSource / Delegate
extension PeoplePickerTextField: UIPickerViewDataSource, UIPickerViewDelegate {

    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        peopleOptions.count
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        "\(peopleOptions[row]) 人"
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        let value = peopleOptions[row]
        setPeople(value, notify: true)
    }
}
