import Foundation

// 游戏棋盘
class GameBoard {
    private(set) var board: [[Int]]
    let size: Int = 9
    
    // 遗传算法优化的评估权重 (来自JavaScript原版)
    private struct Chromosome {
        static let a: Double = 5.44   // X方向碎片化权重
        static let b: Double = 6.17   // Y方向碎片化权重
        static let c: Double = 5.85   // Z方向(九宫格)碎片化权重
        static let d: Double = 3.9    // 整体填充率权重
        static let f: Double = 3.53   // 基准偏移
        static let g: Double = -5.76  // 接近消除行列权重 (负值=越多越好)
        static let h: Double = -0.66  // 连通性权重 (负值=越大连通区越好)
        // 注: JavaScript定义了e:-5.37但未使用
    }
    
    // 预计算的XY方向碎片化评分表 (512种状态)
    private static let xyMap: [Int] = {
        var map = [Int]()
        for state in 0..<512 {
            var divCount: [Int: Int] = [:]
            var currentEmpty = 0
            var binaryState = state
            
            // 分析9位二进制状态
            for _ in 0..<9 {
                let bit = binaryState % 2
                binaryState /= 2
                
                if bit == 1 && currentEmpty > 0 {
                    divCount[currentEmpty, default: 0] += 1
                    currentEmpty = 0
                }
                if bit == 0 {
                    currentEmpty += 1
                }
            }
            if currentEmpty > 0 {
                divCount[currentEmpty, default: 0] += 1
            }
            
            // 计算碎片化分数
            var score = 0
            for (length, count) in divCount {
                score += (10 - length) * count
            }
            map.append(score)
        }
        return map
    }()
    
    // 预计算的Z方向(九宫格)碎片化评分表 (512种状态)
    private static let zMap: [Int] = {
        var map = [Int]()
        for state in 0..<512 {
            var divCount: [Int: Int] = [:]
            var binaryState = state
            var grid = [[Int]]()
            
            // 构建3x3网格
            for row in (0..<3).reversed() {
                var rowData = [Int]()
                for _ in 0..<3 {
                    rowData.append(binaryState % 2)
                    binaryState /= 2
                }
                grid.insert(rowData, at: 0)
            }
            
            // 使用DFS计算连通区域
            var visited = Array(repeating: false, count: 9)
            
            func dfs(_ row: Int, _ col: Int) -> Int {
                guard row >= 0 && row < 3 && col >= 0 && col < 3 else { return 0 }
                let index = row * 3 + col
                guard !visited[index] && grid[row][col] == 0 else { return 0 }
                
                visited[index] = true
                var size = 1
                size += dfs(row + 1, col)
                size += dfs(row, col + 1)
                return size
            }
            
            for row in 0..<3 {
                for col in 0..<3 {
                    let size = dfs(row, col)
                    if size > 0 {
                        divCount[size, default: 0] += 1
                    }
                }
            }
            
            // 计算碎片化分数
            var score = 0
            for (length, count) in divCount {
                score += (10 - length) * count
            }
            map.append(score)
        }
        return map
    }()
    
    init() {
        board = Array(repeating: Array(repeating: 0, count: size), count: size)
    }
    
    // 复制棋盘
    func clone() -> GameBoard {
        let newBoard = GameBoard()
        for i in 0..<size {
            newBoard.board[i] = self.board[i]
        }
        return newBoard
    }
    
    // 切换单元格状态（用于编辑棋盘）
    func toggleCell(x: Int, y: Int) {
        guard x >= 0 && x < size && y >= 0 && y < size else { return }
        board[y][x] = board[y][x] == 0 ? 1 : 0
    }
    
    // 检查是否可以在指定位置放置形状
    func canPlace(shape: BlockShape, at position: (x: Int, y: Int)) -> Bool {
        let (x, y) = position
        
        // 检查边界
        if x < 0 || y < 0 || x + shape.width > size || y + shape.height > size {
            return false
        }
        
        // 检查是否与已有方块重叠
        for row in 0..<shape.height {
            for col in 0..<shape.width {
                let patternIndex = row * shape.width + col
                if shape.pattern[patternIndex] == 1 {
                    if board[y + row][x + col] == 1 {
                        return false
                    }
                }
            }
        }
        
        return true
    }
    
    // 在指定位置放置形状
    func place(shape: BlockShape, at position: (x: Int, y: Int)) {
        let (x, y) = position
        
        for row in 0..<shape.height {
            for col in 0..<shape.width {
                let patternIndex = row * shape.width + col
                if shape.pattern[patternIndex] == 1 {
                    board[y + row][x + col] = 1
                }
            }
        }
    }
    
    // 检查并消除满行、满列、满 3x3 宫格
    func checkAndEliminate() -> Int {
        var eliminatedCells: Set<String> = []
        var eliminatedCount = 0
        
        // 检查行
        for row in 0..<size {
            if isRowFull(row) {
                for col in 0..<size {
                    eliminatedCells.insert("\(row),\(col)")
                }
                eliminatedCount += 1
            }
        }
        
        // 检查列
        for col in 0..<size {
            if isColumnFull(col) {
                for row in 0..<size {
                    eliminatedCells.insert("\(row),\(col)")
                }
                eliminatedCount += 1
            }
        }
        
        // 检查 3x3 宫格
        for blockRow in 0..<3 {
            for blockCol in 0..<3 {
                if isBlockFull(blockRow: blockRow, blockCol: blockCol) {
                    for row in 0..<3 {
                        for col in 0..<3 {
                            let actualRow = blockRow * 3 + row
                            let actualCol = blockCol * 3 + col
                            eliminatedCells.insert("\(actualRow),\(actualCol)")
                        }
                    }
                    eliminatedCount += 1
                }
            }
        }
        
        // 清除被消除的方块
        for cell in eliminatedCells {
            let coords = cell.split(separator: ",")
            let row = Int(coords[0])!
            let col = Int(coords[1])!
            board[row][col] = 0
        }
        
        return eliminatedCount
    }
    
    // 检查是否有可以消除的行列或宫格
    func hasEliminatableLines() -> Bool {
        // 检查行
        for row in 0..<size {
            if isRowFull(row) {
                return true
            }
        }
        
        // 检查列
        for col in 0..<size {
            if isColumnFull(col) {
                return true
            }
        }
        
        // 检查 3x3 宫格
        for blockRow in 0..<3 {
            for blockCol in 0..<3 {
                if isBlockFull(blockRow: blockRow, blockCol: blockCol) {
                    return true
                }
            }
        }
        
        return false
    }
    
    // 检查行是否已满
    private func isRowFull(_ row: Int) -> Bool {
        for col in 0..<size {
            if board[row][col] == 0 {
                return false
            }
        }
        return true
    }
    
    // 检查列是否已满
    private func isColumnFull(_ col: Int) -> Bool {
        for row in 0..<size {
            if board[row][col] == 0 {
                return false
            }
        }
        return true
    }
    
    // 检查 3x3 宫格是否已满
    private func isBlockFull(blockRow: Int, blockCol: Int) -> Bool {
        for row in 0..<3 {
            for col in 0..<3 {
                let actualRow = blockRow * 3 + row
                let actualCol = blockCol * 3 + col
                if board[actualRow][actualCol] == 0 {
                    return false
                }
            }
        }
        return true
    }
    
    // MARK: - 评估函数 (移植自JavaScript原版)
    
    // 计算X方向(列)的碎片化程度
    private func getX() -> Double {
        var totalScore = 0
        
        for col in 0..<size {
            var state = 0
            for row in 0..<size {
                state = state * 2 + board[row][col]
            }
            totalScore += GameBoard.xyMap[state]
        }
        
        let normalized = Double(totalScore) / Double(size * 45)
        return (normalized * 100).rounded() / 100
    }
    
    // 计算Y方向(行)的碎片化程度
    private func getY() -> Double {
        var totalScore = 0
        
        for row in 0..<size {
            var state = 0
            for col in 0..<size {
                state = state * 2 + board[row][col]
            }
            totalScore += GameBoard.xyMap[state]
        }
        
        let normalized = Double(totalScore) / Double(size * 45)
        return (normalized * 100).rounded() / 100
    }
    
    // 计算Z方向(九宫格内)的碎片化程度
    private func getZ() -> Double {
        var totalScore = 0
        
        for blockSet in 0..<9 {
            let blockRow = blockSet / 3
            let blockCol = blockSet % 3
            var state = 0
            
            for row in 0..<3 {
                for col in 0..<3 {
                    let actualRow = blockRow * 3 + row
                    let actualCol = blockCol * 3 + col
                    state = state * 2 + board[actualRow][actualCol]
                }
            }
            totalScore += GameBoard.zMap[state]
        }
        
        let normalized = Double(totalScore) / Double(size * 45)
        return (normalized * 100).rounded() / 100
    }
    
    // 计算整体填充率 (0-1)
    private func getW() -> Double {
        var filledCount = 0
        for row in 0..<size {
            for col in 0..<size {
                filledCount += board[row][col]
            }
        }
        let ratio = Double(filledCount) / Double(size * size)
        return (ratio * 100).rounded() / 100
    }
    
    // 计算接近消除的行列数 (0-1)
    private func getT() -> Double {
        var nearCompleteCount = 0
        
        // 检查行
        for row in 0..<size {
            if isRowFull(row) {
                nearCompleteCount += 1
            }
        }
        
        // 检查列
        for col in 0..<size {
            if isColumnFull(col) {
                nearCompleteCount += 1
            }
        }
        
        // 检查九宫格
        for blockRow in 0..<3 {
            for blockCol in 0..<3 {
                if isBlockFull(blockRow: blockRow, blockCol: blockCol) {
                    nearCompleteCount += 1
                }
            }
        }
        
        let ratio = Double(nearCompleteCount) / Double(3 * size)
        return (ratio * 100).rounded() / 100
    }
    
    // 计算连通区域的碎片化程度
    private func getS() -> Double {
        var visited = Array(repeating: Array(repeating: false, count: size), count: size)
        var divCount: [Int: Int] = [:]
        
        func dfs(_ row: Int, _ col: Int) -> Int {
            guard row >= 0 && row < size && col >= 0 && col < size else { return 0 }
            guard !visited[row][col] && board[row][col] == 0 else { return 0 }
            
            visited[row][col] = true
            var areaSize = 1
            areaSize += dfs(row + 1, col)
            areaSize += dfs(row, col + 1)
            areaSize += dfs(row + 1, col + 1)
            return areaSize
        }
        
        for row in 0..<size {
            for col in 0..<size {
                let areaSize = dfs(row, col)
                if areaSize > 0 {
                    divCount[areaSize, default: 0] += 1
                }
            }
        }
        
        var score = 0
        for (length, count) in divCount {
            score += (size * size + 1 - length) * count
        }
        
        let normalized = Double(score) / Double(size * size * 45)
        return (normalized * 100).rounded() / 100
    }
    
    // 完整的棋盘状态评估 (使用遗传算法优化的权重)
    func evaluateStatus() -> Double {
        let x = getX()
        let y = getY()
        let z = getZ()
        let w = getW()
        let t = getT()
        let s = getS()
        
        let score = Chromosome.a * x +
                    Chromosome.b * y +
                    Chromosome.c * z +
                    Chromosome.d * w +
                    Chromosome.f +
                    Chromosome.g * t +
                    Chromosome.h * s
        
        return abs(score)  // 返回绝对值,越小越好
    }
    
    // 计算棋盘得分（用于 AI 评估）- 保留旧方法用于兼容
    func evaluateScore() -> Double {
        return evaluateStatus()
    }
    
    // 清空棋盘
    func clear() {
        board = Array(repeating: Array(repeating: 0, count: size), count: size)
    }
    
    // 设置棋盘状态
    func setBoard(_ newBoard: [[Int]]) {
        guard newBoard.count == size else { return }
        for i in 0..<size {
            guard newBoard[i].count == size else { return }
            board[i] = newBoard[i]
        }
    }
}
