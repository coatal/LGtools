import Foundation

class PersistenceManager {
    static let shared = PersistenceManager()
    private let defaults = UserDefaults.standard
    
    private let kLastSelectedSoldier = "lastSelectedSoldier"
    private let kLastSelectedBuffs = "lastSelectedBuffs"
    private let kLastCustomBonus = "lastCustomBonus"
    private let kLastCalculationMode = "lastCalculationMode"
    
    private init() {}
    
    // 保存最后选择的士兵
    func saveLastSelectedSoldier(_ soldierId: Int) {
        defaults.set(soldierId, forKey: kLastSelectedSoldier)
    }
    
    // 获取最后选择的士兵ID
    func getLastSelectedSoldierId() -> Int {
        return defaults.integer(forKey: kLastSelectedSoldier)
    }
    
    // 保存选中的加成状态
    func saveSelectedBuffs(_ buffs: [Buff]) {
        let selectedBuffIds = buffs.filter { $0.isSelected }.map { $0.id }
        defaults.set(selectedBuffIds, forKey: kLastSelectedBuffs)
    }
    
    // 获取上次选中的加成ID列表
    func getLastSelectedBuffIds() -> [Int] {
        return defaults.array(forKey: kLastSelectedBuffs) as? [Int] ?? []
    }
    
    // 保存自定义加成
    func saveCustomBonus(_ bonus: Double) {
        defaults.set(bonus, forKey: kLastCustomBonus)
    }
    
    // 获取上次的自定义加成
    func getLastCustomBonus() -> Double {
        return defaults.double(forKey: kLastCustomBonus)
    }
    
    // 保存计算模式
    func saveCalculationMode(_ mode: CalculationMode) {
        defaults.set(mode.rawValue, forKey: kLastCalculationMode)
    }
    
    // 获取上次的计算模式
    func getLastCalculationMode() -> CalculationMode {
        let rawValue = defaults.integer(forKey: kLastCalculationMode)
        return CalculationMode(rawValue: rawValue) ?? .timeBasedCalculation
    }
}