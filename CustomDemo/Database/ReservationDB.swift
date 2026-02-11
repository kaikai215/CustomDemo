//
//  ReservationDB.swift
//  CustomDemo
//
//  Created by kai on 2025/12/18.
//

import Foundation
import SQLite
import UIKit

final class ReservationDB {
    // MARK: - Singleton
    static let shared = ReservationDB()

    // MARK: - SQLite core
    private let db: Connection
    private let reservations = Table("reservations")
    
    // MARK: - Columns
    private let id = SQLite.Expression<Int64>("id") // 資料表主鍵
    private let name = SQLite.Expression<String>("name") //姓名
    private let phone = SQLite.Expression<String>("phone") //電話
    private let adultCount = SQLite.Expression<Int>("adult_count") //大人人數
    private let childCount = SQLite.Expression<Int>("child_count") //小孩人數
    private let needChildSeat = SQLite.Expression<Bool>("need_child_seat") //是否需要兒童椅
    private let purpose = SQLite.Expression<String?>("purpose") //用餐目的
    private let reservedAt = SQLite.Expression<Date>("reserved_at") //訂位日期
    private let note = SQLite.Expression<String?>("note") //備註
    private let status = SQLite.Expression<String>("status") //狀態
    
    
    //MARK: - Init (找路徑 + 連線 + 建表)
    private init() {
        let url = FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask) // App 可寫入的資料夾（資料庫檔案會存在這裡）
            .first!
            .appendingPathComponent("reservation.sqlite3")

        do {
            db = try Connection(url.path) // 打開/建立這個 sqlite 檔案
            createTableIfNeeded() // 確保表存在（第一次會建表，之後就略過）
        } catch {
            fatalError("Database connection failed: \(error)")
        }
    }
    
    // MARK: - Table
    private func createTableIfNeeded() {
        do {
            try db.run(reservations.create(ifNotExists: true) { table in
                table.column(id, primaryKey: .autoincrement)
                table.column(name)
                table.column(phone)
                table.column(adultCount)
                table.column(childCount)
                table.column(needChildSeat)
                table.column(purpose)
                table.column(reservedAt)
                table.column(note)
                table.column(status)
            })
        } catch {
            fatalError("Create reservations table failed: \(error)")
        }
    }
}

// MARK: - CRUD
extension ReservationDB {
    /// 新增一筆訂位
    func insert(_ form: Reservation) -> Bool {
        let insert = reservations.insert(
            name <- form.name,
            phone <- form.phone,
            adultCount <- form.adultCount,
            childCount <- form.childCount,
            needChildSeat <- form.needChildSeat,
            purpose <- form.purpose?.rawValue,
            reservedAt <- form.reservedAt,
            note <- form.note,
            status <- form.status.rawValue
        )

        do {
            try db.run(insert)
            return true
        } catch {
            print("Insert failed:", error)
            return false
        }
    }
    
    /// 取出全部資料（依 id 由新到舊）
    func fetchAll() -> [Reservation] {
        do {
            return try db.prepare(reservations.order(id.desc)).map { row in
                Reservation(
                    id: row[id],
                    name: row[name],
                    phone: row[phone],
                    adultCount: row[adultCount],
                    childCount: row[childCount],
                    needChildSeat: row[needChildSeat],
                    purpose: row[purpose].flatMap(Reservation.Purpose.init(rawValue:)),
                    reservedAt: row[reservedAt],
                    note: row[note],
                    status: Reservation.Status(rawValue: row[status]) ?? .pending
                )
            }
        } catch {
            print("Fetch failed:", error)
            return []
        }
    }
    
    /// 只更新狀態（報到/取消）
    func updateStatus(id rid: Int64, status newStatus: Reservation.Status) -> Bool {
        let row = reservations.filter(id == rid)
        do {
            try db.run(row.update(status <- newStatus.rawValue))
            return true
        } catch {
            print("Update status failed:", error)
            return false
        }
    }
    
    /// 更新整筆資料（編輯）
    func update(_ r: Reservation) -> Bool {
        guard let rid = r.id else {
            print("Update failed: missing id")
            return false
        }

        let row = reservations.filter(id == rid)

        do {
            try db.run(row.update(
                name <- r.name,
                phone <- r.phone,
                adultCount <- r.adultCount,
                childCount <- r.childCount,
                needChildSeat <- r.needChildSeat,
                purpose <- r.purpose?.rawValue,
                reservedAt <- r.reservedAt,
                note <- r.note,
                status <- r.status.rawValue
            ))
            return true
        } catch {
            print("Update failed:", error)
            return false
        }
    }
}
