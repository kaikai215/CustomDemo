//
//  ViewController.swift
//  CustomDemo
//
//  Created by kai on 2025/12/16.
//

import UIKit

class ViewController: UIViewController {
    
    // MARK: - Outlets
    @IBOutlet weak var errorName: UILabel!
    @IBOutlet weak var errorPhone: UILabel!
    @IBOutlet weak var nameTextField: BaseTextField!
    @IBOutlet weak var phoneTextField: BaseTextField!
    
    @IBOutlet weak var adultCountTextField: PeoplePickerTextField!
    @IBOutlet weak var childCountTextField: PeoplePickerTextField!
    @IBOutlet weak var childSeatStackView: UIStackView!
    @IBOutlet weak var childSeatSwitch: UISwitch!
    @IBOutlet weak var errorAdultLabel: UILabel!
    
    @IBOutlet weak var reservedAtTextField: DatePickerTextField!
    @IBOutlet weak var errorDateLabel: UILabel!
    
    @IBOutlet weak var birthdayButton: SelectableButton!
    @IBOutlet weak var dateButton: SelectableButton!
    @IBOutlet weak var anniversaryButton: SelectableButton!
    @IBOutlet weak var familyButton: SelectableButton!
   
    private lazy var purposeButtons: [SelectableButton] = [
        birthdayButton,dateButton,anniversaryButton,familyButton
    ]
    @IBOutlet weak var noteTextView: UITextView!
    
    
    // MARK: - Edit State
    /// nil = 新增模式；有值 = 編輯模式（更新該 id）
    private var editingId: Int64?
    /// 編輯時保留原本狀態（避免你編輯內容時把 checkedIn/canceled 變回 pending）
    private var editingStatus: Reservation.Status = .pending

    deinit {
        NotificationCenter.default.removeObserver(self, name: .editReservation, object: nil)
    }
    
    private var shouldResetOnAppear = true
    
    private var selectedPurposeValue: Reservation.Purpose?
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        if shouldResetOnAppear {
            resetForm()               // 手動切回表單，就回到新增
        }
        shouldResetOnAppear = true    // 下次預設會清空
        
        updateNavigationTitle()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindActions()
        refreshUIState()
        bindNotifications()
        updateNavigationTitle()
    }
    
    // MARK: - Actions
    @IBAction func submitButton(_ sender: Any) {
        guard validateForm() else { return }

        let isEditing = (editingId != nil)
        let reservation = buildReservation()

        let ok = isEditing
        ? ReservationDB.shared.update(reservation)
        : ReservationDB.shared.insert(reservation)

        guard ok else { return }

        handleSubmitSuccess(isEditing: isEditing)
    }
    
    // MARK: - Notifications
    private func bindNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleEditReservation(_:)),
            name: .editReservation,
            object: nil
        )
    }

    @objc private func handleEditReservation(_ noti: Notification) {
        guard let r = noti.object as? Reservation else { return }
        
        shouldResetOnAppear = false
        enterEditMode(with: r)
    }

    // MARK: - Setup
    private func setupUI() {
        setErrorHidden(true)
        childSeatStackView.isHidden = true
        childSeatSwitch.isOn = false
        // 備註區與其他輸入框一致：白底、圓角、細邊框
        noteTextView.layer.cornerRadius = 10
        noteTextView.layer.borderWidth = 1
        noteTextView.layer.borderColor = UIColor.label.cgColor
    }

    private func bindActions() {
        // 大人人數改變 -> 控制小孩是否可選
        adultCountTextField.onPeopleChanged = { [weak self] _ in
            self?.updateChildAvailability()
        }

        // 小孩人數改變 -> 控制兒童椅區塊顯示
        childCountTextField.onPeopleChanged = { [weak self] _ in
            self?.updateChildSeatVisibility()
        }

        // 用餐目的：單選
        purposeButtons.forEach { button in
            button.onTap = { [weak self] tapped in
                self?.selectPurposeButton(tapped)
            }
        }
    }

    private func refreshUIState() {
        updateChildAvailability()
        updateChildSeatVisibility()
    }

    // MARK: - Edit Mode
    private func enterEditMode(with r: Reservation) {
        editingId = r.id
        editingStatus = r.status
        fillForm(with: r)
        refreshUIState()
        updateNavigationTitle()
    }

    private func fillForm(with r: Reservation) {
        nameTextField.text = r.name
        phoneTextField.text = r.phone

        adultCountTextField.resetPeople(to: r.adultCount)
        childCountTextField.resetPeople(to: r.childCount)

        childSeatStackView.isHidden = (r.childCount == 0)
        childSeatSwitch.isOn = r.needChildSeat

        reservedAtTextField.setDate(r.reservedAt)
        noteTextView.text = r.note ?? ""

        purposeButtons.forEach { $0.isSelected = false }
        selectedPurposeValue = r.purpose
        if let purpose = r.purpose {
            switch purpose {
            case .birthday: birthdayButton.isSelected = true
            case .date: dateButton.isSelected = true
            case .anniversary: anniversaryButton.isSelected = true
            case .family: familyButton.isSelected = true
            }
        }
    }

    // MARK: - Submit Success
    private func handleSubmitSuccess(isEditing: Bool) {
        showSuccessAlert(message: isEditing ? "更新成功" : "新增成功")

        // 不管新增/編輯，成功後都回到「乾淨的新增狀態」
        resetForm()

        // 編輯完成：回列表 tab（列表在 index 1）
        if isEditing {
            tabBarController?.selectedIndex = 1
        }
    }

    private func showSuccessAlert(message: String) {
        let alert = UIAlertController(title: "成功", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "確定", style: .default))
        present(alert, animated: true)
    }
    
    private func updateNavigationTitle() {
        navigationItem.title = (editingId == nil) ? "新增表單" : "編輯表單"
    }

    private func resetForm() {
        // 清欄位
        nameTextField.text = ""
        phoneTextField.text = ""
        noteTextView.text = ""

        adultCountTextField.resetPeople(to: 0)
        childCountTextField.resetPeople(to: 0)

        childSeatSwitch.isOn = false
        childSeatStackView.isHidden = true

        reservedAtTextField.reset()

        purposeButtons.forEach { $0.isSelected = false }
        selectedPurposeValue = nil

        // 清錯誤
        setErrorHidden(true)

        // 清編輯狀態（回到新增模式）
        editingId = nil
        editingStatus = .pending

        // 更新 UI 狀態
        refreshUIState()
        
        updateNavigationTitle()
    }

    // MARK: - Validation
    private func validateForm() -> Bool {
        let nameOK = !trimmedText(from: nameTextField).isEmpty
        let phoneOK = !trimmedText(from: phoneTextField).isEmpty
        let adultOK = adultCountTextField.selectedPeople > 0
        let dateOK = (reservedAtTextField.selectedDate != nil)

        errorName.isHidden = nameOK
        errorPhone.isHidden = phoneOK
        errorAdultLabel.isHidden = adultOK
        errorDateLabel.isHidden = dateOK

        if !nameOK { nameTextField.becomeFirstResponder(); return false }
        if !phoneOK { phoneTextField.becomeFirstResponder(); return false }
        if !adultOK { adultCountTextField.becomeFirstResponder(); return false }
        if !dateOK { reservedAtTextField.becomeFirstResponder(); return false }

        return true
    }

    private func setErrorHidden(_ hidden: Bool) {
        errorName.isHidden = hidden
        errorPhone.isHidden = hidden
        errorAdultLabel.isHidden = hidden
        errorDateLabel.isHidden = hidden
    }

    // MARK: - UI State Updates
    private func selectPurposeButton(_ selectedButton: SelectableButton) {
        // 先算出你點的是哪個 purpose
        let tappedPurpose: Reservation.Purpose? = {
            switch selectedButton {
            case birthdayButton: return .birthday
            case dateButton: return .date
            case anniversaryButton: return .anniversary
            case familyButton: return .family
            default: return nil
            }
        }()

        // 如果點到「同一個已選的」→ 取消
        if selectedPurposeValue == tappedPurpose {
            purposeButtons.forEach { $0.isSelected = false }
            selectedPurposeValue = nil
            return
        }

        // 否則：正常單選
        purposeButtons.forEach { $0.isSelected = ($0 == selectedButton) }
        selectedPurposeValue = tappedPurpose
    }

    private func updateChildSeatVisibility() {
        let childCount = childCountTextField.selectedPeople
        let shouldShow = childCount >= 1

        childSeatStackView.isHidden = !shouldShow
        if !shouldShow { childSeatSwitch.isOn = false }
    }

    private func updateChildAvailability() {
        let adultCount = adultCountTextField.selectedPeople
        let canSelectChild = adultCount >= 1

        childCountTextField.isEnabled = canSelectChild
        childCountTextField.alpha = canSelectChild ? 1.0 : 0.5

        if !canSelectChild {
            childCountTextField.resetPeople(to: 0)
            updateChildSeatVisibility()
        }
    }

    // MARK: - Build Model
    private func buildReservation() -> Reservation {
        Reservation(
            id: editingId,
            name: trimmedText(from: nameTextField),
            phone: trimmedText(from: phoneTextField),
            adultCount: adultCountTextField.selectedPeople,
            childCount: childCountTextField.selectedPeople,
            needChildSeat: childSeatStackView.isHidden ? false : childSeatSwitch.isOn,
            purpose: selectedPurposeValue,
            reservedAt: reservedAtTextField.selectedDate ?? Date(),
            note: trimmedText(from: noteTextView),
            status: (editingId == nil) ? .pending : editingStatus
        )
    }

    // MARK: - Helpers
    private func trimmedText(from textField: UITextField) -> String {
        (textField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func trimmedText(from textView: UITextView) -> String {
        (textView.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
