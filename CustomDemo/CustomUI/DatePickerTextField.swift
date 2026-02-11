//
//  DatePickerTextField.swift
//  CustomDemo
//
//  Created by kai on 2025/12/17.
//

import UIKit

@IBDesignable
final class DatePickerTextField: BaseTextField {

    // MARK: - Public
    /// 使用者改變日期時會回呼（setDate/reset 預設不觸發）
    var onDateChanged: ((Date) -> Void)?

    /// 對外只讀：目前選到的日期（nil = 尚未選）
    private(set) var selectedDate: Date?

    // MARK: - Inspectables
    /// 是否包含時間（true = 日期+時間，false = 只有日期）
    @IBInspectable var includeTime: Bool = true {
        didSet { applyPickerModeAndDefaultFormat() }
    }

    /// 分鐘間隔（5、10、15...）
    @IBInspectable var minuteInterval: Int = 5 {
        didSet { datePicker.minuteInterval = max(1, minuteInterval) }
    }

    /// 最早可選時間：現在 + minOffsetMinutes（例：30 表示至少晚 30 分鐘）
    @IBInspectable var minOffsetMinutes: Int = 0 {
        didSet { updateMinimumDate() }
    }

    /// 顯示格式（includeTime=true 建議 yyyy/MM/dd HH:mm；false 建議 yyyy/MM/dd）
    @IBInspectable var displayFormat: String = "yyyy/MM/dd HH:mm" {
        didSet { updateTextFromPicker(notify: false) }
    }

    // MARK: - Private
    private let datePicker = UIDatePicker()
    private let formatter = DateFormatter()

    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    override func prepareForInterfaceBuilder() {
        super.prepareForInterfaceBuilder()
        setup()
    }

    // MARK: - Setup
    private func setup() {
        tintColor = .clear
        if (placeholder ?? "").isEmpty {
            placeholder = "請選擇日期"
        }

        // DatePicker 外觀/模式
        if #available(iOS 14.0, *) {
            datePicker.preferredDatePickerStyle = .wheels
        }
        datePicker.locale = Locale(identifier: "zh_TW")

        applyPickerModeAndDefaultFormat()
        datePicker.minuteInterval = max(1, minuteInterval)
        updateMinimumDate()

        datePicker.addTarget(self, action: #selector(pickerValueChanged), for: .valueChanged)

        inputView = datePicker
        inputAccessoryView = makeToolbar()

        formatter.locale = datePicker.locale
        formatter.timeZone = .current

        // 初始不選日期（保留 nil），只顯示 placeholder
        selectedDate = nil
        text = ""
    }

    private func makeToolbar() -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()

        let flex = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done = UIBarButtonItem(title: "完成", style: .done, target: self, action: #selector(doneTapped))

        toolbar.items = [flex, done]
        return toolbar
    }

    // MARK: - Picker config
    private func applyPickerModeAndDefaultFormat() {
        datePicker.datePickerMode = includeTime ? .dateAndTime : .date

        // 若 includeTime 變動，讓 displayFormat 跟著合理預設（避免顯示到不該顯示的 HH:mm）
        if includeTime {
            if !displayFormat.contains("H") { displayFormat = "yyyy/MM/dd HH:mm" }
        } else {
            if displayFormat.contains("H") { displayFormat = "yyyy/MM/dd" }
        }
    }

    private func updateMinimumDate() {
        if minOffsetMinutes <= 0 {
            datePicker.minimumDate = Date()
        } else {
            datePicker.minimumDate = Date().addingTimeInterval(TimeInterval(minOffsetMinutes * 60))
        }
    }

    // MARK: - Actions
    @objc private func pickerValueChanged() {
        updateTextFromPicker(notify: true)
    }

    @objc private func doneTapped() {
        updateTextFromPicker(notify: true)
        resignFirstResponder()
    }

    // MARK: - Update UI
    private func updateTextFromPicker(notify: Bool) {
        let date = datePicker.date
        selectedDate = date

        formatter.dateFormat = displayFormat
        text = formatter.string(from: date)

        if notify {
            onDateChanged?(date)
        }
    }

    // MARK: - Public API
    /// 外部設定日期（通常用在「編輯模式」回填），預設不觸發 onDateChanged
    func setDate(_ date: Date, notify: Bool = false) {
        selectedDate = date
        datePicker.date = date

        formatter.dateFormat = displayFormat
        text = formatter.string(from: date)

        if notify {
            onDateChanged?(date)
        }
    }

    /// 清空（回到未選狀態）
    func reset() {
        selectedDate = nil
        text = ""
    }
}
