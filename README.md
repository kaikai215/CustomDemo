//
//  README.md
//  CustomDemo
//
//  Created by kai on 2025/12/22.
//

# CustomDemo App (iOS)

一個使用 **UIKit + SQLite** 開發的餐廳訂位管理 App，
用於練習 **表單流程、資料狀態管理、與本地資料儲存**，
並模擬實際商用 App 的訂位管理情境。

---

## 專案簡介

此專案為一個 iOS Side Project，主要功能為餐廳訂位的新增、編輯與管理。
App 採用 **Tab Bar** 架構，分為「訂位表單」與「訂位列表」兩個頁面，
並使用 **SQLite** 作為本地資料庫，支援完整 CRUD 與訂位狀態管理。

---

## 📱 App 畫面

|  |  |  |
|:---:|:---:|:---:|
| ![CustomDemo 01](CustomDemo01.png)<br>**CustomDemo 01** | ![CustomDemo 02](CustomDemo02.png)<br>**CustomDemo 02** | ![CustomDemo 03](CustomDemo03.png)<br>**CustomDemo 03** |
| ![CustomDemo 04](CustomDemo04.png)<br>**CustomDemo 04** | ![CustomDemo 05](CustomDemo05.png)<br>**CustomDemo 05** | ![CustomDemo 06](CustomDemo06.png)<br>**CustomDemo 06** |
| ![CustomDemo 07](CustomDemo07.png)<br>**CustomDemo 07** | ![CustomDemo 08](CustomDemo08.png)<br>**CustomDemo 08** | ![CustomDemo 09](CustomDemo09.png)<br>**CustomDemo 09** |

---

## 主要功能

### 訂位表單
- 新增訂位（姓名、電話、人數、日期、備註）
- 編輯既有訂位（共用同一份表單）
- 表單驗證（必填欄位檢查）
- 依大人人數動態控制小孩人數選擇
- 小孩人數 > 0 時顯示兒童椅選項
- 用餐目的單選（生日 / 約會 / 週年 / 家庭）

---

### 訂位列表
- 顯示所有訂位資料（自訂 TableView Cell）
- 動態高度 Cell（支援多行備註）
- 顯示訂位狀態：
  - 待報到
  - 已報到
  - 已取消
- Swipe Actions：
  - 右滑「報到」
  - 左滑「取消」
- 點擊 Cell 進入編輯模式

---

## 資料與狀態管理

- 使用 SQLite 作為本地資料庫
- 自行定義資料表 schema
- 支援：
  - 新增（Insert）
  - 查詢（Fetch）
  - 更新（Update）
- 訂位狀態以 `enum` 管理：
  - `pending`
  - `checkedIn`
  - `canceled`
- 編輯模式透過 `id` 判斷新增 / 更新流程

---

## 技術重點

- UIKit
  - Storyboard + XIB
  - Custom TableViewCell
- SQLite.swift
  - 本地資料儲存
  - Schema 管理
- 自訂 UI 元件
  - `BaseTextField`（共用外觀、padding、輸入限制）
  - `PeoplePickerTextField`（人數選擇）
  - `DatePickerTextField`（日期 / 時間選擇）
  - `SelectableButton`（單選按鈕）
- Tab Bar 狀態處理
  - 避免編輯狀態在切換分頁時殘留
- 狀態驅動 UI
  - 依訂位狀態調整 Cell 顯示樣式

---

## 專案結構概覽
├── ViewControllers
│   ├── ViewController
│   └── ReservationListViewController
│
├── Views
│   ├── ReservationCell.xib
│   └── ReservationCell.swift
│
├── CustomUI
│   ├── BaseTextField.swift
│   ├── PeoplePickerTextField.swift
│   ├── DatePickerTextField.swift
│   └── SelectableButton.swift
│
├── Model
│   └── Reservation.swift
│
├── Database
│   └── ReservationDB.swift

---

## 開發目的與學習重點

- 練習將一個功能「從 UI 到資料層完整做完」
- 熟悉 UIKit 實務中：
  - 表單狀態管理
  - 編輯 / 新增流程
  - 本地資料儲存
- 練習封裝可重用 UI 元件
- 強化對實際商用 App 流程的理解

---

## 授權

此專案為個人 Side Project，僅供學習和展示用途。

---

## 👤 作者

Created by kai
