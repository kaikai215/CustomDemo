//
//  ReservationCell.swift
//  CustomDemo
//
//  Created by kai on 2025/12/19.
//

import UIKit

class ReservationCell: UITableViewCell {
    
    // MARK: - Identifier
    static let reuseIdentifier = "ReservationCell"

    // MARK: - Outlets
    @IBOutlet weak var phoneLabel: UILabel!
    @IBOutlet weak var reservedAtLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var noteLabel: UILabel!
    @IBOutlet weak var peopleLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var purposeLabel: UILabel!
    @IBOutlet weak var childSeatLabel: UILabel!
    
    // MARK: - Formatter
    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_TW")
        f.dateFormat = "yyyy/MM/dd HH:mm"
        return f
    }()
    
    // MARK: - Lifecycle
    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        noteLabel.numberOfLines = 0
    }

    // MARK: - Configure
    func configure(with r: Reservation) {
        configureText(with: r)
        configureStatus(r.status)
    }

    private func configureText(with r: Reservation) {
        nameLabel.text = "姓名：\(r.name)"
        phoneLabel.text = "電話：\(r.phone)"
        reservedAtLabel.text = "日期：\(Self.formatter.string(from: r.reservedAt))"
        peopleLabel.text = "大人 \(r.adultCount)｜小孩 \(r.childCount)"
        
        if let purpose = r.purpose {
            purposeLabel.text = "用餐目的：\(purpose.displayText)"
        } else {
            purposeLabel.text = "用餐目的：(未指定)"
        }
        
        // 兒童椅：需要才顯示，不需要就隱藏
        if r.needChildSeat {
            childSeatLabel.isHidden = false
            childSeatLabel.text = "需要兒童椅"
        } else {
            childSeatLabel.isHidden = true
            childSeatLabel.text = nil
        }

        // 備註
        if let note = r.note, !note.isEmpty {
            noteLabel.text = "備註：\(note)"
        } else {
            noteLabel.text = "（無備註）"
        }
    }

    private func configureStatus(_ status: Reservation.Status) {
        switch status {
        case .pending:
            statusLabel.text = "待報到"
            contentView.alpha = 1.0
        case .checkedIn:
            statusLabel.text = "✅ 已報到"
            contentView.alpha = 1.0
        case .canceled:
            statusLabel.text = "❌ 已取消"
            contentView.alpha = 0.5
        }
    }
}
