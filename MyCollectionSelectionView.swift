//
//  MyCollectionSelectionView.swift
//  WordsForest
//
//  Created by Nami .T on 2025/11/04.→2026/12/05 bug fixed
//
//
//  MyCollectionSelectionView.swift
//  WordsForest
//

import SwiftUI

struct MyCollectionSelectionView: View {
    @ObservedObject private var store = HomeworkStore.shared
    @Binding var selectedDifficulty: SpellingDifficulty
    @Binding var selectedIDs: Set<UUID>
    let onStart: ([WordCard]) -> Void
    @Environment(\.dismiss) private var dismiss

    private let maxPick = 5

    var body: some View {
        let collection = store.collectionFavorites
        let availableIDs = Set(collection.map(\.id))
        let validSelectedIDs = selectedIDs.intersection(availableIDs)

        ScrollViewReader { proxy in
            VStack(spacing: 12) {

                // MARK: - ヘッダ

                VStack(spacing: 2) {
                    Text("💗 My Collection から 5つ選んでね")
                        .font(.title3)
                        .bold()

                    ZStack {
                        Text("選択中：\(validSelectedIDs.count) / \(maxPick)")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        HStack {
                            Spacer()

                            AlphabetJumpControl(
                                words: collection.map { $0.word }
                            ) { letter in
                                jumpToInitial(
                                    letter,
                                    in: collection,
                                    proxy: proxy
                                )
                            }
                        }
                    }
                    .frame(height: 44)
                }
                .padding(.top, 4)

                // MARK: - 単語リスト

                List(collection) { card in
                    Button {
                        toggle(
                            card.id,
                            availableIDs: availableIDs
                        )
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(card.word)
                                    .font(.headline)

                                Text(
                                    "\(card.pos.jaTitle)　\(card.meanings.joined(separator: " / "))"
                                )
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Image(
                                systemName: validSelectedIDs.contains(card.id)
                                    ? "checkmark.circle.fill"
                                    : "circle"
                            )
                            .foregroundStyle(
                                validSelectedIDs.contains(card.id)
                                    ? Color.pink
                                    : Color.secondary
                            )
                        }
                        .contentShape(Rectangle())
                    }
                    .disabled(
                        validSelectedIDs.count >= maxPick &&
                        !validSelectedIDs.contains(card.id)
                    )
                    .buttonStyle(.plain)
                    .id(card.id)
                }
                .listStyle(.plain)

                // MARK: - 難易度表示

                Text(
                    selectedDifficulty == .easy
                        ? "難易度：⭐️ 使う文字だけ"
                        : "難易度：⭐️⭐️ いらない文字1つあり"
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.bottom, 4)

                // MARK: - 開始ボタン

                Button {
                    // 開始直前にも最新の My Collection から選択内容を確定する
                    let latestCollection = store.collectionFavorites

                    selectedIDs.formIntersection(
                        latestCollection.map(\.id)
                    )

                    let chosen = latestCollection.filter {
                        selectedIDs.contains($0.id)
                    }

                    guard chosen.count == maxPick else {
                        return
                    }

                    onStart(chosen)
                } label: {
                    Text("✅ スペリングチャレンジ開始！")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(validSelectedIDs.count != maxPick)
                .opacity(
                    validSelectedIDs.count == maxPick
                        ? 1
                        : 0.5
                )
                .animation(
                    .default,
                    value: validSelectedIDs.count
                )

                // MARK: - キャンセル

                Button("キャンセル") {
                    dismiss()
                }
                .padding(.bottom, 8)
            }
            .padding(.horizontal)
        }
        .onChange(of: availableIDs, initial: true) { _, newIDs in
            // My Collection から外れた単語は選択状態からも外す
            selectedIDs.formIntersection(newIDs)
        }
        .navigationTitle("💗 My Collection")
        .navigationBarTitleDisplayMode(.inline)
        .tint(.blue)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                    }
                }
                .tint(.blue)
            }
        }
    }

    // MARK: - A〜Z 頭文字ジャンプ

    private func jumpToInitial(
        _ letter: String,
        in collection: [WordCard],
        proxy: ScrollViewProxy
    ) {
        guard let target = collection.first(where: {
            AlphabetJumpControl.initialLetter(of: $0.word) == letter
        }) else {
            return
        }

        DispatchQueue.main.async {
            proxy.scrollTo(
                target.id,
                anchor: .top
            )
        }
    }

    // MARK: - 選択

    private func toggle(
        _ id: UUID,
        availableIDs: Set<UUID>
    ) {
        selectedIDs.formIntersection(availableIDs)

        guard availableIDs.contains(id) else {
            return
        }

        if selectedIDs.contains(id) {
            selectedIDs.remove(id)
        } else if selectedIDs.count < maxPick {
            selectedIDs.insert(id)
        }
    }
}
