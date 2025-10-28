import Foundation
import Combine
import UIKit

class BlockPuzzleViewModel: ObservableObject {
    @Published var board: GameBoard
    @Published var currentShapes: [BlockShape] = []
    @Published var solution: Solution?
    @Published var currentStepIndex: Int = 0
    @Published var totalScore: Int = 0
    @Published var round: Int = 0
    @Published var isCalculating: Bool = false
    @Published var statusMessage: String = "点击'开始游戏'按钮"
    @Published var gameState: GameState = .initial
    @Published var pendingElimination: Bool = false  // 是否有待消除的行列
    @Published var isEditingBoard: Bool = false      // 是否处于编辑盘面模式
    @Published var animatingCells: Set<String> = []  // 正在动画的单元格 (格式: "row,col")
    @Published var eliminatingLines: Set<Int> = []   // 正在消除的行列 (行号0-8, 列号10-18)
    
    enum GameState {
        case initial
        case selectingShapes
        case calculating
        case placingShapes
        case gameOver
    }
    
    private let solver = PuzzleSolver()
    private let shapeLibrary = ShapeLibrary.shared
    private let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
    private let successFeedback = UINotificationFeedbackGenerator()
    
    init() {
        self.board = GameBoard()
        impactFeedback.prepare()
        successFeedback.prepare()
    }
    
    // 开始新游戏
    func startNewGame() {
        board.clear()
        currentShapes = []
        solution = nil
        currentStepIndex = 0
        totalScore = 0
        round = 0
        pendingElimination = false
        isEditingBoard = false
        gameState = .selectingShapes
        statusMessage = "请从方块库选择 3 个形状"
    }
    
    // 切换编辑盘面模式
    func toggleEditMode() {
        isEditingBoard.toggle()
        if isEditingBoard {
            statusMessage = "编辑模式：点击格子切换状态"
        } else {
            statusMessage = "已退出编辑模式"
        }
    }
    
    // 随机选择形状
    func selectRandomShapes() {
        currentShapes = shapeLibrary.getRandomShapes(count: 3)
        gameState = .selectingShapes
        statusMessage = "已选择 3 个形状，点击'计算最优解'开始"
    }
    
    // 手动选择形状
    func selectShape(_ shape: BlockShape) {
        guard currentShapes.count < 3 else { return }
        currentShapes.append(shape)
        
        if currentShapes.count == 3 {
            statusMessage = "已选择 3 个形状，点击'计算最优解'开始"
        } else {
            statusMessage = "已选择 \(currentShapes.count)/3 个形状"
        }
    }
    
    // 移除选中的形状
    func removeShape(at index: Int) {
        guard index >= 0 && index < currentShapes.count else { return }
        currentShapes.remove(at: index)
        statusMessage = "已选择 \(currentShapes.count)/3 个形状"
    }
    
    // 清空选择
    func clearShapes() {
        currentShapes.removeAll()
        statusMessage = "请从方块库选择 3 个形状"
    }
    
    // 计算最优解
    func calculateSolution() {
        guard currentShapes.count == 3 else {
            statusMessage = "请先选择 3 个形状"
            return
        }
        
        isCalculating = true
        gameState = .calculating
        statusMessage = "正在计算最优解..."
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            let solution = self.solver.solve(board: self.board, shapes: self.currentShapes)
            
            DispatchQueue.main.async {
                self.isCalculating = false
                self.solution = solution
                self.currentStepIndex = 0
                
                if let sol = solution, !sol.steps.isEmpty {
                    self.gameState = .placingShapes
                    self.statusMessage = "计算完成！点击'下一步'查看放置方案"
                } else {
                    self.gameState = .gameOver
                    self.statusMessage = "无法放置所有形状，游戏结束"
                }
            }
        }
    }
    
    // 执行下一步
    func nextStep() {
        guard let solution = solution else { return }
        
        // 如果有待消除的，先执行消除
        if pendingElimination {
            performElimination()
            return
        }
        
        guard currentStepIndex < solution.steps.count else {
            // 所有步骤完成，开始下一轮
            finishRound()
            return
        }
        
        let step = solution.steps[currentStepIndex]
        
        // 收集即将动画的单元格
        var cellsToAnimate: Set<String> = []
        for row in 0..<step.shape.height {
            for col in 0..<step.shape.width {
                let index = row * step.shape.width + col
                if step.shape.pattern[index] == 1 {
                    let boardRow = step.position.y + row
                    let boardCol = step.position.x + col
                    cellsToAnimate.insert("\(boardRow),\(boardCol)")
                }
            }
        }
        
        // 启动动画
        animatingCells = cellsToAnimate
        
        // 延迟放置方块，让动画播放
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self else { return }
            
            // 触觉反馈 - 放置方块
            self.impactFeedback.impactOccurred()
            
            // 在棋盘上放置方块
            self.board.place(shape: step.shape, at: step.position)
            
            // 添加方块放置得分
            self.totalScore += step.shape.score
            
            // 检查是否可以消除（但不执行）
            let canEliminate = self.board.hasEliminatableLines()
            
            self.currentStepIndex += 1
            
            // 清除动画状态
            self.animatingCells.removeAll()
            
            if canEliminate {
                self.pendingElimination = true
                self.statusMessage = "已放置方块！点击'执行消除'确认消除"
            } else {
                if self.currentStepIndex < solution.steps.count {
                    self.statusMessage = "第 \(self.currentStepIndex)/\(solution.steps.count) 步完成，点击'下一步'继续"
                } else {
                    self.statusMessage = "本轮完成！得分：\(self.totalScore)，点击'下一轮'"
                }
            }
        }
    }
    
    // 执行消除
    func performElimination() {
        // 先找出要消除的行列
        var linesToEliminate: Set<Int> = []
        for row in 0..<9 {
            if board.board[row].allSatisfy({ $0 == 1 }) {
                linesToEliminate.insert(row)
            }
        }
        for col in 0..<9 {
            var isFull = true
            for row in 0..<9 {
                if board.board[row][col] == 0 {
                    isFull = false
                    break
                }
            }
            if isFull {
                linesToEliminate.insert(col + 10) // 列号偏移10避免与行号冲突
            }
        }
        
        // 启动消除动画
        eliminatingLines = linesToEliminate
        
        // 延迟执行实际消除
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else { return }
            
            // 触觉反馈 - 成功消除
            self.successFeedback.notificationOccurred(.success)
            
            let eliminatedLines = self.board.checkAndEliminate()
            
            // 更新分数
            let eliminationBonus = [0, 18, 42, 66, 90, 114, 132, 150, 168]
            let lineScore = eliminatedLines > 0 && eliminatedLines <= 8 ? eliminationBonus[eliminatedLines] : 0
            
            self.totalScore += lineScore
            
            self.pendingElimination = false
            self.eliminatingLines.removeAll()
            
            if self.currentStepIndex < (self.solution?.steps.count ?? 0) {
                self.statusMessage = "消除完成！第 \(self.currentStepIndex)/\(self.solution?.steps.count ?? 0) 步，点击'下一步'继续"
            } else {
                self.statusMessage = "本轮完成！得分：\(self.totalScore)，点击'下一轮'"
            }
        }
    }
    
    // 完成当前轮
    private func finishRound() {
        round += 1
        currentShapes = []
        solution = nil
        currentStepIndex = 0
        pendingElimination = false
        gameState = .selectingShapes
        statusMessage = "第 \(round) 轮完成，请选择新的形状"
    }
    
    // 重置游戏
    func resetGame() {
        startNewGame()
    }
    
    // 编辑棋盘（手动设置初始状态）
    func toggleCell(x: Int, y: Int) {
        guard x >= 0 && x < 9 && y >= 0 && y < 9 else { return }
        guard isEditingBoard || gameState == .initial || gameState == .selectingShapes else { return }
        board.toggleCell(x: x, y: y)
        // 强制触发 UI 更新
        objectWillChange.send()
    }
}
