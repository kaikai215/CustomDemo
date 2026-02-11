//
//  BaseLabel.swift
//  CustomDemo
//
//  Created by kai on 2025/12/16.
//

import UIKit

@IBDesignable
class BaseLabel: UILabel {
    
    //MARK: Padding
    @IBInspectable var paddingTop: CGFloat = 0 {
        didSet {
            invalidateIntrinsicContentSize() //尺寸要重算
            setNeedsDisplay() //畫面要重畫
        }
    }
    @IBInspectable var paddingLeft: CGFloat = 0 {
        didSet {
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
        }
    }
    
    @IBInspectable var paddingBottom: CGFloat = 0 {
        didSet {
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
        }
    }
    
    @IBInspectable var paddingRight: CGFloat = 0 {
        didSet {
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
        }
    }
    
    //把四個padding打包成一個UIKit看得懂的格式
    private var textInsets: UIEdgeInsets {
        UIEdgeInsets(
            top: paddingTop,
            left: paddingLeft,
            bottom: paddingBottom,
            right: paddingRight
            )
    }
    
    //MARK: Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder:NSCoder) {
        super.init(coder: coder)
        commonInit()
    }
    
    override func prepareForInterfaceBuilder() {
        super.prepareForInterfaceBuilder()
        commonInit()
    }
    
    private func commonInit() {
        //預設外觀
        font = UIFont.systemFont(ofSize: 14)
        textColor = .label
        numberOfLines = 0
    }
    
    //MARK: Padding 支援
    //決定文字畫在哪
    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: textInsets))
    }
    
    //告訴 Auto Layout 這個 Label 要多大
    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(
            width: size.width + paddingLeft + paddingRight,
            height: size.height + paddingTop + paddingBottom
        )
    }
}

