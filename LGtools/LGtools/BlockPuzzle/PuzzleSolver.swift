import Foundation

// 放置步骤
struct PlacementStep {
    let shape: BlockShape
    let position: (x: Int, y: Int)
}

// 求解方案
struct Solution {
    var steps: [PlacementStep] = []
    var score: Int = 0
    var streak: Int = 0
    var eliminationCount: Int = 0
    var statusScore: Double = 0.0  // 棋盘状态评估分数 (越小越好)
    
    mutating func addStep(_ step: PlacementStep, eliminatedLines: Int, newStreak: Int) {
        steps.append(step)
        eliminationCount += eliminatedLines
        
        // 计算得分 - 匹配JS逻辑
        let baseScore = step.shape.score
        
        if eliminatedLines > 0 {
            // 有消除时: 基础分 + 消除奖励 + 旧streak*5
            let eliminationBonus = [0, 18, 42, 66, 90, 114, 132, 150, 168]
            let lineScore = eliminatedLines <= 8 ? eliminationBonus[eliminatedLines] : 0
            let streakBonus = streak * 5  // 使用旧的streak值!
            score += baseScore + lineScore + streakBonus
        } else {
            // 无消除时: 只加基础分
            score += baseScore
        }
        
        streak = newStreak  // 更新为新的streak
    }
}

// AI 求解器
class PuzzleSolver {
    private var bestSolution: Solution?
    private let maxDepth = 3  // 最多放置 3 个方块
    
    // 求解最优方案
    func solve(board: GameBoard, shapes: [BlockShape]) -> Solution? {
        bestSolution = nil
        
        // 生成所有可能的排列组合
        let permutations = generatePermutations(shapes)
        
        for (_, permutation) in permutations.enumerated() {
            var currentSolution = Solution()
            searchBestPlacement(
                board: board.clone(),
                shapes: permutation,
                currentIndex: 0,
                solution: currentSolution,
                currentStreak: 0
            )
        }
        
        return bestSolution
    }
    
    // DFS 搜索最佳放置方案
    private func searchBestPlacement(
        board: GameBoard,
        shapes: [BlockShape],
        currentIndex: Int,
        solution: Solution,
        currentStreak: Int
    ) {
        // 如果所有形状都已放置
        if currentIndex >= shapes.count {
            updateBestSolution(solution, board: board)
            return
        }
        
        let shape = shapes[currentIndex]
        var foundValidPlacement = false
        
        // 尝试所有可能的位置
        for y in 0...(9 - shape.height) {
            for x in 0...(9 - shape.width) {
                if board.canPlace(shape: shape, at: (x, y)) {
                    foundValidPlacement = true
                    
                    // 创建新的棋盘状态
                    let newBoard = board.clone()
                    newBoard.place(shape: shape, at: (x, y))
                    
                    // 检查并消除
                    let eliminatedLines = newBoard.checkAndEliminate()
                    let newStreak = eliminatedLines > 0 ? currentStreak + 1 : 0
                    
                    // 创建新的解决方案
                    var newSolution = solution
                    let step = PlacementStep(shape: shape, position: (x, y))
                    newSolution.addStep(step, eliminatedLines: eliminatedLines, newStreak: newStreak)
                    
                    // 递归搜索下一个形状
                    searchBestPlacement(
                        board: newBoard,
                        shapes: shapes,
                        currentIndex: currentIndex + 1,
                        solution: newSolution,
                        currentStreak: newStreak
                    )
                }
            }
        }
        
        // 如果当前形状无法放置，且已经有部分步骤，更新最佳方案
        if !foundValidPlacement && solution.steps.count > 0 {
            updateBestSolution(solution, board: board)
        }
    }
    
    // 更新最佳方案
    private func updateBestSolution(_ solution: Solution, board: GameBoard) {
        // 计算当前方案的棋盘状态评分
        var solutionWithStatus = solution
        solutionWithStatus.statusScore = board.evaluateStatus()
        
        guard let best = bestSolution else {
            bestSolution = solutionWithStatus
            return
        }
        
        // 第一优先级: 得分越高越好
        if solutionWithStatus.score > best.score {
            bestSolution = solutionWithStatus
        } else if solutionWithStatus.score == best.score {
            // 第二优先级: 连击越多越好
            if solutionWithStatus.streak > best.streak {
                bestSolution = solutionWithStatus
            } else if solutionWithStatus.streak == best.streak {
                // 第三优先级: 棋盘状态评估 (evaluateStatus返回值越小越好!)
                if solutionWithStatus.statusScore < best.statusScore {
                    bestSolution = solutionWithStatus
                }
            }
        }
    }
    
    // 生成排列组合
    private func generatePermutations(_ shapes: [BlockShape]) -> [[BlockShape]] {
        guard shapes.count > 0 else { return [] }
        guard shapes.count > 1 else { return [shapes] }
        
        var result: [[BlockShape]] = []
        
        for i in 0..<shapes.count {
            let current = shapes[i]
            var remaining = shapes
            remaining.remove(at: i)
            
            let subPermutations = generatePermutations(remaining)
            for perm in subPermutations {
                result.append([current] + perm)
            }
        }
        
        return result
    }
}
