//
//  Reservation.swift
//  CustomDemo
//
//  Created by kai on 2025/12/18.
//

import Foundation

/// 餐廳訂位資料模型
/// 對應資料庫中的 `reservations` 資料表
struct Reservation {

    /// 資料庫主鍵（新增時為 nil，寫入資料庫後產生）
    let id: Int64?

    /// 訂位人姓名
    let name: String

    /// 聯絡電話
    let phone: String

    /// 大人人數
    let adultCount: Int

    /// 小孩人數
    let childCount: Int

    /// 是否需要兒童椅
    let needChildSeat: Bool

    /// 用餐目的
    let purpose: Purpose?

    /// 訂位日期與時間
    let reservedAt: Date

    /// 備註
    let note: String?

    /// 訂位狀態
    var status: Status
}

// MARK: - Enums
extension Reservation {

    /// 用餐目的
    enum Purpose: String {
        case birthday      // 生日
        case date          // 約會
        case anniversary   // 週年紀念
        case family        // 家庭聚餐
    }

    /// 訂位狀態
    enum Status: String {
        case pending       // 待報到
        case checkedIn     // 已報到
        case canceled      // 已取消
    }
}

extension Reservation.Purpose {
    var displayText: String {
        switch self {
        case .birthday: return "慶生"
        case .date: return "約會"
        case .anniversary: return "週年紀念"
        case .family: return "家庭聚餐"
        }
    }
}
