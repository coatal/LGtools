import Foundation

// 计算模式
enum CalculationMode: Int {
    case timeBasedCalculation = 0    // 基于时间计算
    case countBasedCalculation = 1   // 基于数量计算
    case powerBasedCalculation = 2   // 基于战力计算
}

// 士兵类型模型
struct SoldierType: Identifiable, Hashable {
    let id: Int
    let name: String
    let trainTime: Double    // 训练时间（秒）
    let combatPower: Double  // 战斗力
    
    static let defaultSoldiers: [SoldierType] = [
        SoldierType(id: 0, name: "T1", trainTime: 18, combatPower: 4),
        SoldierType(id: 7, name: "T8", trainTime: 115, combatPower: 33),
        SoldierType(id: 8, name: "T9", trainTime: 150, combatPower: 45),
        SoldierType(id: 9, name: "T10", trainTime: 195, combatPower: 60),
        SoldierType(id: 10, name: "T11", trainTime: 260, combatPower: 80)
    ]
    
    static func findById(_ id: Int) -> SoldierType {
        return defaultSoldiers.first { $0.id == id } ?? defaultSoldiers[0]
    }
}

// 加成道具模型
struct Buff: Identifiable, Hashable {
    let id: Int
    let name: String
    let percent: Double
    var isSelected: Bool
    
    static let defaultBuffs: [Buff] = [
        Buff(id: 1, name: "加速药10%", percent: 0.10, isSelected: false),
        Buff(id: 2, name: "加速药30%", percent: 0.30, isSelected: false),
        Buff(id: 3, name: "加速药50%", percent: 0.50, isSelected: false),
        Buff(id: 4, name: "战复300%", percent: 3.00, isSelected: false),
        Buff(id: 5, name: "训练之杖20%", percent: 0.20, isSelected: false),
        Buff(id: 6, name: "王国30%", percent: 0.30, isSelected: false)
    ]
    
    static func getBuffsWithSavedState() -> [Buff] {
        let savedIds = PersistenceManager.shared.getLastSelectedBuffIds()
        return defaultBuffs.map { buff in
            var newBuff = buff
            newBuff.isSelected = savedIds.contains(buff.id)
            return newBuff
        }
    }
}