import SwiftUI

class CalculatorViewModel: ObservableObject {
    @Published var selectedMode: CalculationMode {
        didSet {
            PersistenceManager.shared.saveCalculationMode(selectedMode)
        }
    }
    @Published var selectedSoldier: SoldierType {
        didSet {
            PersistenceManager.shared.saveLastSelectedSoldier(selectedSoldier.id)
        }
    }
    @Published var buffs: [Buff] {
        didSet {
            PersistenceManager.shared.saveSelectedBuffs(buffs)
        }
    }
    @Published var customBonusPercent: Double {
        didSet {
            PersistenceManager.shared.saveCustomBonus(customBonusPercent)
        }
    }
    
    // 输入值
    @Published var inputTime: Double = 0      // 时间（小时）
    @Published var inputCount: Double = 0     // 数量
    @Published var inputPower: Double = 0     // 战力
    
    // 计算结果
    @Published var resultTime: Double = 0     // 时间（小时）
    @Published var resultCount: Double = 0    // 数量
    @Published var resultPower: Double = 0    // 战力
    
    init() {
        // 初始化必须在属性观察器之前完成
        self.selectedMode = .timeBasedCalculation
        self.selectedSoldier = SoldierType.defaultSoldiers[0]
        self.buffs = Buff.defaultBuffs
        self.customBonusPercent = 0
        
        // 从持久化存储加载上次的设置
        self.selectedMode = PersistenceManager.shared.getLastCalculationMode()
        self.selectedSoldier = SoldierType.findById(PersistenceManager.shared.getLastSelectedSoldierId())
        self.buffs = Buff.getBuffsWithSavedState()
        self.customBonusPercent = PersistenceManager.shared.getLastCustomBonus()
    }
    
    // 获取总加成百分比
    private func getTotalBonus() -> Double {
        let buffBonus = buffs.filter { $0.isSelected }.reduce(0.0) { $0 + $1.percent }
        return buffBonus + (customBonusPercent / 100.0)
    }
    
    // 计算
    func calculate() {
        let totalBonus = getTotalBonus()
        
        switch selectedMode {
        case .timeBasedCalculation:
            // 基于时间计算数量和战力
            guard inputTime > 0 else {
                resultCount = 0
                resultPower = 0
                return
            }
            let totalSeconds = inputTime * 3600
            let count = totalSeconds / (selectedSoldier.trainTime / (1 + totalBonus))
            resultCount = max(0, count)
            resultPower = (count * selectedSoldier.combatPower) / 10000
            
        case .countBasedCalculation:
            // 基于数量计算时间和战力
            guard inputCount > 0 else {
                resultTime = 0
                resultPower = 0
                return
            }
            let totalSeconds = inputCount * selectedSoldier.trainTime / (1 + totalBonus)
            resultTime = max(0, totalSeconds / 3600)
            resultPower = (inputCount * selectedSoldier.combatPower) / 10000
            
        case .powerBasedCalculation:
            // 基于战力计算时间和数量
            guard inputPower > 0 else {
                resultCount = 0
                resultTime = 0
                return
            }
            let count = (inputPower * 10000) / selectedSoldier.combatPower
            let totalSeconds = count * selectedSoldier.trainTime / (1 + totalBonus)
            resultCount = max(0, count)
            resultTime = max(0, totalSeconds / 3600)
        }
    }
}