//
//  ViewController.swift
//  Phase8-2
//
//  Created by Damir Stojanov on 20.10.2026..
//

import UIKit

class ViewController: UIViewController {
    let items = SymbolItem.library
    var filteredItems: [SymbolItem] = SymbolItem.library

    let cellRegistration = UICollectionView.CellRegistration<UICollectionViewListCell, SymbolItem> { cell, indexPath, item in
        var content = cell.defaultContentConfiguration()
        content.image = UIImage(systemName: item.symbolName)
        content.text = item.label
        content.secondaryText = item.description
        cell.contentConfiguration = content
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "List App"
        label.font = .systemFont(ofSize: 25, weight: .bold)

        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    lazy var searchBar: UISearchBar = {
        let searchBar = UISearchBar()
        searchBar.delegate = self
        searchBar.placeholder = "Search symbols..."
        searchBar.searchBarStyle = .minimal

        searchBar.translatesAutoresizingMaskIntoConstraints = false
        return searchBar
    }()

    lazy var singleColumnListCollectionView: UICollectionView = {
        let layout = UICollectionViewCompositionalLayout.list(using: .init(appearance: .plain))
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.dataSource = self
        return collectionView
    }()

    lazy var threeColumnCollectionView: UICollectionView = {
        let layout = UICollectionViewCompositionalLayout { _, environment in
            let columns = environment.traitCollection.userInterfaceIdiom == .pad ? 3 : 1
            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0 / CGFloat(columns)),
                heightDimension: .estimated(60)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            let groupSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .estimated(60)
            )
            let group = NSCollectionLayoutGroup.horizontal(
                layoutSize: groupSize,
                repeatingSubitem: item,
                count: columns
            )
            return NSCollectionLayoutSection(group: group)
        }
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.keyboardDismissMode = .onDrag
        collectionView.dataSource = self
        return collectionView
    }()

    lazy var rotateButton: UIButton = {
        let button = UIButton()
        var config = UIButton.Configuration.filled()
        config.title = "Rotate"
        config.image = UIImage(systemName: "rotate.right")
        config.imagePlacement = .leading
        config.imagePadding = 10

        button.configuration = config
        button.addTarget(self, action: #selector(rotateList), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.

        determineDevice()

        view.backgroundColor = .systemBackground
        view.addSubview(titleLabel)
        view.addSubview(searchBar)
//        view.addSubview(singleColumnListCollectionView)
        view.addSubview(threeColumnCollectionView)
        view.addSubview(rotateButton)
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
            searchBar.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            searchBar.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
//            singleColumnListCollectionView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
//            singleColumnListCollectionView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
//            singleColumnListCollectionView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
//            singleColumnListCollectionView.bottomAnchor.constraint(equalTo: rotateButton.topAnchor, constant: -10),
            threeColumnCollectionView.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 10),
            threeColumnCollectionView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            threeColumnCollectionView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            threeColumnCollectionView.bottomAnchor.constraint(equalTo: rotateButton.topAnchor, constant: -10),
            rotateButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            rotateButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10)
        ])
    }

    func determineDevice() {
        let idiom = UIDevice.current.userInterfaceIdiom
        switch idiom {
            case .phone: print("determineDevice() - IDIOM: iPhone")
            case .pad: print("determineDevice() - IDIOM: iPad")
            default: print("determineDevice() - IDIOM: Other")
        }
    }
}

extension ViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        filteredItems.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        collectionView.dequeueConfiguredReusableCell(using: cellRegistration, for: indexPath, item: filteredItems[indexPath.item])
    }
}

extension ViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            filteredItems = items
        } else {
            filteredItems = items.filter { $0.label.localizedCaseInsensitiveContains(searchText) }
        }
        threeColumnCollectionView.reloadData()
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

