//
//  DebugCenterView.swift
//  WordsForest
//
//  Created by Nami .T on 2026/01/19.
//

import SwiftUI

#if DEBUG
struct DebugCenterView: View {
    @EnvironmentObject private var hw: HomeworkState

    var body: some View {
        List {
            Section("履歴（安全）") {
                Button("履歴のゴミだけ掃除") {
                    hw.debugPruneHistory()
                }
            }

            Section("コラム（注意）") {
                Button("コラムを初期状態に戻す") {
                    ColumnStore.shared.resetToSeedForDebug()
                }
            }

            Section("宿題（注意）") {
                Button("履歴を全消去") {
                    hw.debugClearHistory()
                }

                Button("キャッシュ（今サイクル表示用）だけ消す") {
                    hw.debugClearCachedHomeworkOnly()
                }

                Button("宿題を本番前の初期状態に戻す") {
                    hw.debugResetHomeworkToFreshStart()
                }
            }
            
            Section("固定パック（危険）") {
                Button("今回分の固定パックを消去") {
                    HomeworkPackStore.shared.clear(
                        cycleIndex: hw.currentCycleIndex,
                        pair: hw.currentPair
                    )
                    hw.clearCachedHomeworkAll()
                    hw.refresh()
                }

                Button("固定パックを全消去") {
                    HomeworkPackStore.shared.debugClearAllPacks()
                    hw.clearCachedHomeworkAll()
                    hw.refresh()
                }
            }
        }
        .navigationTitle("DEBUGセンター")
    }
}
#endif
