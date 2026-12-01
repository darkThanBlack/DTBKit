//
//  SGI18NViewController.swift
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

    final class SGI18NViewController: DTB.BaseViewController {

        private var keys: [String] = []

        override func viewDidLoad() {
            super.viewDidLoad()

            loadViews(in: view)
        }

        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)

            reload()
        }

        private func loadViews(in box: UIView) {
            box.addSubview(headerStack)
            box.addSubview(tableView)

            headerStack.snp.makeConstraints { make in
                make.top.equalToSuperview()
                make.leading.equalToSuperview().inset(16 + SGI18NCell.keyWidth + 12)
                make.trailing.equalToSuperview().inset(16)
                make.height.equalTo(36)
            }
            tableView.snp.makeConstraints { make in
                make.top.equalTo(headerStack.snp.bottom)
                make.left.right.bottom.equalToSuperview()
            }
        }

        private func reload() {
            keys = DTB.ThemeManager.shared.debugSnapshot.strings.keys.sorted()
            refreshHeader()
            tableView.reloadData()
        }

        private func refreshHeader() {
            let current = DTB.ThemeManager.shared.context.language.key
            for label in headerLabels {
                let active = label.text == current
                label.textColor = active ? DTB.SampleDepends.themeColor() : DTB.SampleDepends.text2Color()
                label.font = UIFont.systemFont(ofSize: 12, weight: active ? .bold : .medium)
            }
        }

        private lazy var headerLabels: [UILabel] = DTB.LanguageMode.supported.map { mode in
            let lb = UILabel()
            lb.text = mode.rawValue
            lb.textAlignment = .center
            lb.font = UIFont.systemFont(ofSize: 12, weight: .medium)
            lb.textColor = DTB.SampleDepends.text2Color()
            return lb
        }

        private lazy var headerStack = UIStackView(arrangedSubviews: headerLabels)
            .dtb.axis(.horizontal).distribution(.fillEqually).spacing(8).value

        private lazy var tableView: UITableView = {
            let tv = UITableView.dtb.plain(self, cells: [DTB.SGI18NCell.self])
            tv.rowHeight = UITableView.automaticDimension
            tv.estimatedRowHeight = 60
            return tv
        }()
    }
}

extension DTB.SGI18NViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return keys.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: DTB.SGI18NCell = tableView.dtb.dequeueReusableCellEnsured(indexPath)
        let key = keys[indexPath.row]
        cell.config(key: key, values: DTB.ThemeManager.shared.debugSnapshot.strings[key] ?? [:])
        return cell
    }
}
