//
//  SGI18NCell.swift
//  DTBKit
//
//  Created by moonShadow on 2026/9/10
//
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//


import UIKit

extension DTB {

    final class SGI18NCell: DTB.BaseTableViewCell {

        static let keyWidth: CGFloat = 120

        func config(key: String, values: [String: String]) {
            keyLabel.text = key
            valueLabels.enumerated().forEach { index, label in
                label.text = values[DTB.LanguageMode.supported[index].rawValue] ?? ""
            }
        }

        override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
            super.init(style: style, reuseIdentifier: reuseIdentifier)
            loadViews(in: contentView)
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        private func loadViews(in box: UIView) {
            box.addSubview(contentStack)
            contentStack.snp.makeConstraints { make in
                make.edges.equalToSuperview().inset(UIEdgeInsets(top: 10, left: 16, bottom: 10, right: 16))
            }
            keyLabel.snp.makeConstraints { make in
                make.width.equalTo(Self.keyWidth)
            }
        }

        private lazy var contentStack = UIStackView(arrangedSubviews: [keyLabel, valueStack])
            .dtb.axis(.horizontal).alignment(.top).spacing(12).value

        private lazy var valueStack = UIStackView(arrangedSubviews: valueLabels)
            .dtb.axis(.horizontal).distribution(.fillEqually).spacing(8).value

        private lazy var valueLabels: [UILabel] = DTB.LanguageMode.supported.map { _ in makeValueLabel() }

        private lazy var keyLabel: UILabel = {
            let lb = UILabel()
            lb.font = UIFont.systemFont(ofSize: 12, weight: .regular)
            lb.textColor = DTB.SampleDepends.text2Color()
            lb.numberOfLines = 0
            return lb
        }()

        private func makeValueLabel() -> UILabel {
            let lb = UILabel()
            lb.font = UIFont.systemFont(ofSize: 15, weight: .regular)
            lb.textColor = DTB.SampleDepends.textColor()
            lb.numberOfLines = 0
            return lb
        }
    }
}
