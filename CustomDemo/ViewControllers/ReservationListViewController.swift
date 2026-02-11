//
//  ReservationListViewController.swift
//  CustomDemo
//
//  Created by kai on 2025/12/18.
//

import UIKit

class ReservationListViewController: UIViewController {
    
    // MARK: - Outlets
    @IBOutlet weak var tableView: UITableView!
    
    // MARK: - Data
    private var items: [Reservation] = []
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadData()
    }

    // MARK: - Setup
    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self

        tableView.register(
            UINib(nibName: "ReservationCell", bundle: nil),
            forCellReuseIdentifier: ReservationCell.reuseIdentifier
        )

        // 若你的 xib 有多行備註，建議打開自動高度
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 140
    }

    // MARK: - Data
    private func reloadData() {
        items = ReservationDB.shared.fetchAll()
        tableView.reloadData()
        
        view.backgroundColor = .systemGroupedBackground
        tableView.backgroundColor = .clear
    }

    // MARK: - Actions
    private func checkIn(at indexPath: IndexPath) {
        let r = items[indexPath.row]
        guard let rid = r.id else { return }

        _ = ReservationDB.shared.updateStatus(id: rid, status: .checkedIn)
        reloadData()
    }

    private func cancel(at indexPath: IndexPath) {
        let r = items[indexPath.row]
        guard let rid = r.id else { return }

        _ = ReservationDB.shared.updateStatus(id: rid, status: .canceled)
        reloadData()
    }

    private func edit(at indexPath: IndexPath) {
        let r = items[indexPath.row]

        // 送到表單頁編輯
        NotificationCenter.default.post(name: .editReservation, object: r)

        // 切到表單 tab（假設表單在 index 0）
        tabBarController?.selectedIndex = 0
    }
}

// MARK: - UITableViewDataSource
extension ReservationListViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: ReservationCell.reuseIdentifier,
            for: indexPath
        ) as? ReservationCell else {
            return UITableViewCell()
        }

        cell.configure(with: items[indexPath.row])
        return cell
    }
}

// MARK: - Empty State
extension ReservationListViewController {

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        guard items.isEmpty else { return nil }
        let label = UILabel()
        label.text = "尚無預約\n可至「表單」新增訂位"
        label.numberOfLines = 0
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.font = .preferredFont(forTextStyle: .body)
        return label
    }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        items.isEmpty ? 120 : 0
    }
}

// MARK: - UITableViewDelegate
extension ReservationListViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {

        let checkIn = UIContextualAction(style: .normal, title: "報到") { [weak self] _, _, done in
            self?.checkIn(at: indexPath)
            done(true)
        }

        let cancel = UIContextualAction(style: .destructive, title: "取消") { [weak self] _, _, done in
            self?.cancel(at: indexPath)
            done(true)
        }

        return UISwipeActionsConfiguration(actions: [cancel, checkIn])
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        edit(at: indexPath)
    }
}
