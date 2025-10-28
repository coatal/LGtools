import SwiftUI

struct BlockPuzzleView: View {
    @StateObject private var viewModel = BlockPuzzleViewModel()
    @State private var showShapeLibrary = false
    @Environment(\.colorScheme) var colorScheme
    
    let blockColors = [
        Color(red: 0.74, green: 0.66, blue: 0.0),   // 0: 黄色
        Color(red: 0.03, green: 0.76, blue: 0.38),   // 1: 绿色
        Color(red: 0.07, green: 0.59, blue: 1.0),    // 2: 蓝色
        Color(red: 0.51, green: 0.51, blue: 1.0),    // 3: 紫色
        Color(red: 0.8, green: 0.61, blue: 0.0),     // 4: 橙色
        Color(red: 0.98, green: 0.32, blue: 0.32)    // 5: 红色
    ]
    
    // 深色模式友好的背景色
    private var emptyBackgroundColor1: Color {
        colorScheme == .dark ? Color(.systemGray5) : Color(.systemGray5)
    }
    
    private var emptyBackgroundColor2: Color {
        colorScheme == .dark ? Color(.systemGray6) : Color(.systemGray6)
    }
    
    private var filledCellColor: Color {
        colorScheme == .dark ? Color.green.opacity(0.9) : Color.green
    }
    
    var body: some View {
        GeometryReader { geometry in
            let isLandscape = geometry.size.width > geometry.size.height
            let isIPad = UIDevice.current.userInterfaceIdiom == .pad
            
            if isIPad && isLandscape {
                iPadLandscapeLayout
            } else if isLandscape {
                landscapeLayout
            } else {
                portraitLayout
            }
        }
        .navigationTitle("方块拼图求解器")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var portraitLayout: some View {
        ScrollView {
            VStack(spacing: 16) {
                // 状态和得分
                statusSection
                
                // 棋盘
                boardView
                    .padding(.horizontal)
                
                // 当前选择的形状(始终显示,以便选择方块)
                if viewModel.gameState == .selectingShapes {
                    selectedShapesView
                        .padding(.horizontal)
                }
                
                // 控制按钮
                controlButtons
                    .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .sheet(isPresented: $showShapeLibrary) {
            ShapeLibraryView(viewModel: viewModel, isPresented: $showShapeLibrary)
        }
    }
    
    private var landscapeLayout: some View {
        HStack(spacing: 16) {
            // 左侧：棋盘
            VStack(spacing: 12) {
                statusSection
                    .padding(.horizontal)
                boardView
                    .padding()
            }
            
            // 右侧:形状和控制
            ScrollView {
                VStack(spacing: 16) {
                    if viewModel.gameState == .selectingShapes {
                        selectedShapesView
                    }
                    
                    controlButtons
                }
                .padding()
            }
            .frame(maxWidth: 300)
        }
        .sheet(isPresented: $showShapeLibrary) {
            ShapeLibraryView(viewModel: viewModel, isPresented: $showShapeLibrary)
        }
    }
    
    // iPad横屏专用布局 - 方块库直接显示
    private var iPadLandscapeLayout: some View {
        HStack(spacing: 0) {
            // 左侧：棋盘和控制 (65%)
            VStack(spacing: 8) {
                // 紧凑状态栏
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("得分: \(viewModel.totalScore)")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        Text("轮次: \(viewModel.round)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    if let solution = viewModel.solution {
                        Text("步骤: \(viewModel.currentStepIndex)/\(solution.steps.count)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color(.secondarySystemBackground))
                
                // 棋盘 - 占据剩余所有空间
                boardView
                    .padding(8)
                
                // 控制按钮区域 - 紧凑布局
                VStack(spacing: 6) {
                    Text(viewModel.statusMessage)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    
                    HStack(spacing: 8) {
                        if viewModel.gameState == .initial {
                            Button(action: { viewModel.startNewGame() }) {
                                Text("开始游戏")
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(Color.blue)
                                    .cornerRadius(8)
                            }
                        }
                        
                        if viewModel.gameState == .selectingShapes {
                            Button(action: { viewModel.calculateSolution() }) {
                                Text("开始摆放")
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(viewModel.currentShapes.count == 3 ? Color.blue : Color.gray)
                                    .cornerRadius(8)
                            }
                            .disabled(viewModel.currentShapes.count != 3)
                            
                            Button(action: { viewModel.toggleEditMode() }) {
                                Image(systemName: viewModel.isEditingBoard ? "checkmark.circle.fill" : "square.and.pencil")
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                                    .frame(width: 44, height: 44)
                                    .background(viewModel.isEditingBoard ? Color.green : Color.orange)
                                    .cornerRadius(8)
                            }
                        }
                        
                        if viewModel.gameState == .placingShapes {
                            if viewModel.pendingElimination {
                                Button(action: { viewModel.performElimination() }) {
                                    HStack {
                                        Image(systemName: "trash.fill")
                                        Text("执行消除")
                                    }
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(Color.red)
                                    .cornerRadius(8)
                                }
                            } else {
                                Button(action: { viewModel.nextStep() }) {
                                    Text(viewModel.currentStepIndex < (viewModel.solution?.steps.count ?? 0) ? "下一步" : "下一轮")
                                        .font(.subheadline)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(Color.blue)
                                        .cornerRadius(8)
                                }
                            }
                        }
                        
                        if viewModel.gameState != .initial {
                            Button(action: { viewModel.resetGame() }) {
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                                    .frame(width: 44, height: 44)
                                    .background(Color.red)
                                    .cornerRadius(8)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    
                    if viewModel.isCalculating {
                        ProgressView("计算中...")
                            .font(.caption)
                    }
                }
                .padding(.bottom, 8)
            }
            .frame(maxWidth: .infinity)
            
            Divider()
            
            // 右侧：方块库 (35%)
            VStack(alignment: .leading, spacing: 8) {
                Text("方块库")
                    .font(.headline)
                    .fontWeight(.bold)
                    .padding(.horizontal, 12)
                    .padding(.top, 8)
                
                HStack {
                    Text("已选择: \(viewModel.currentShapes.count)/3")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    if !viewModel.currentShapes.isEmpty {
                        Button(action: { viewModel.clearShapes() }) {
                            Text("清空")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                }
                .padding(.horizontal, 12)
                
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.adaptive(minimum: 70), spacing: 10)
                    ], spacing: 10) {
                        ForEach(ShapeLibrary.shared.shapes) { shape in
                            iPadShapeCell(shape: shape)
                        }
                    }
                    .padding(10)
                }
            }
            .frame(maxWidth: .infinity)
            .background(Color(.systemGroupedBackground))
        }
    }
    
    // iPad紧凑型选择的方块显示
    private var selectedShapesCompact: some View {
        HStack(spacing: 8) {
            Text("已选方块:")
                .font(.headline)
            
            if viewModel.currentShapes.isEmpty {
                Text("请从右侧选择3个方块")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                ForEach(Array(viewModel.currentShapes.enumerated()), id: \.element.id) { index, shape in
                    HStack(spacing: 4) {
                        shapePreview(shape: shape)
                            .frame(width: 50, height: 50)
                        Button(action: { viewModel.removeShape(at: index) }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                    }
                }
                
                if !viewModel.currentShapes.isEmpty {
                    Button(action: { viewModel.clearShapes() }) {
                        Text("清空")
                            .font(.caption)
                            .foregroundColor(.red)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(6)
                    }
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // iPad方块选择单元格
    private func iPadShapeCell(shape: BlockShape) -> some View {
        let selectedCount = viewModel.currentShapes.filter({ $0.id == shape.id }).count
        let canSelect = viewModel.gameState == .selectingShapes && viewModel.currentShapes.count < 3
        
        return VStack(spacing: 8) {
            ZStack {
                shapePreviewForLibrary(shape: shape)
                    .frame(height: 80)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(selectedCount > 0 ? Color.blue.opacity(0.15) : Color(.secondarySystemBackground))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(selectedCount > 0 ? Color.blue : Color.gray.opacity(0.3), lineWidth: selectedCount > 0 ? 3 : 1)
                    )
                
                // 选中数量徽章
                if selectedCount > 0 {
                    VStack {
                        HStack {
                            Spacer()
                            Text("\(selectedCount)")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(width: 24, height: 24)
                                .background(Circle().fill(Color.blue))
                                .padding(6)
                        }
                        Spacer()
                    }
                }
            }
            
            Text("ID: \(shape.id)")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .opacity(canSelect || selectedCount > 0 ? 1.0 : 0.5)
        .onTapGesture {
            if canSelect {
                viewModel.selectShape(shape)
            }
        }
    }
    
    // 方块预览(用于方块库)
    private func shapePreviewForLibrary(shape: BlockShape) -> some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let blockSize = size / 6
            
            ZStack {
                ForEach(0..<shape.height, id: \.self) { row in
                    ForEach(0..<shape.width, id: \.self) { col in
                        if shape.pattern[row * shape.width + col] == 1 {
                            shapeBlockView(row: row, col: col, shape: shape, blockSize: blockSize, size: size)
                        }
                    }
                }
            }
        }
    }
    
    private func shapeBlockView(row: Int, col: Int, shape: BlockShape, blockSize: CGFloat, size: CGFloat) -> some View {
        let spacing: CGFloat = 1
        let x = CGFloat(col) * (blockSize + spacing) + (size - CGFloat(shape.width) * blockSize) / 2
        let y = CGFloat(row) * (blockSize + spacing) + (size - CGFloat(shape.height) * blockSize) / 2
        
        return RoundedRectangle(cornerRadius: 2)
            .fill(blockColors[min(shape.category, blockColors.count - 1)])
            .frame(width: blockSize, height: blockSize)
            .position(x: x + blockSize/2, y: y + blockSize/2)
    }
    
    private var statusSection: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("得分: \(viewModel.totalScore)")
                        .font(.headline)
                    Text("轮次: \(viewModel.round)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    if let solution = viewModel.solution {
                        Text("步骤: \(viewModel.currentStepIndex)/\(solution.steps.count)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Text(viewModel.statusMessage)
                .font(.footnote)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(8)
                .frame(maxWidth: .infinity)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(8)
        }
    }
    
    private var boardView: some View {
        GeometryReader { geometry in
            let boardParams = calculateBoardParams(geometry: geometry)
            
            ZStack {
                // 背景网格
                ForEach(0..<9, id: \.self) { row in
                    ForEach(0..<9, id: \.self) { col in
                        boardCell(row: row, col: col, params: boardParams)
                    }
                }
                
                // 编辑模式提示
                if viewModel.isEditingBoard {
                    Text("编辑模式")
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(6)
                        .background(Color.blue.opacity(0.8))
                        .cornerRadius(6)
                        .position(x: boardParams.size/2, y: 30)
                }
            }
            .frame(width: boardParams.size, height: boardParams.size)
            .frame(maxWidth: .infinity, maxHeight: .infinity) // 居中显示
        }
        .aspectRatio(1, contentMode: .fit)
    }
    
    private struct BoardParams {
        let size: CGFloat
        let blockSize: CGFloat
        let spacing: CGFloat
    }
    
    private func calculateBoardParams(geometry: GeometryProxy) -> BoardParams {
        let isIPad = UIDevice.current.userInterfaceIdiom == .pad
        let isLandscape = geometry.size.width > geometry.size.height
        
        // 根据设备和方向动态调整棋盘尺寸
        let maxSize: CGFloat
        if isIPad && isLandscape {
            // iPad横屏: 使用几乎所有可用空间
            maxSize = min(geometry.size.width * 0.95, geometry.size.height * 0.95)
        } else if isIPad {
            // iPad竖屏: 使用更多空间
            maxSize = min(geometry.size.width * 0.9, geometry.size.height * 0.6)
        } else if isLandscape {
            // iPhone横屏
            maxSize = min(geometry.size.width * 0.5, geometry.size.height * 0.8)
        } else {
            // iPhone竖屏
            maxSize = min(geometry.size.width, geometry.size.height)
        }
        
        let size = min(maxSize, 600) // iPad最大600pt
        let blockSize = (size - 40) / 9
        let spacing: CGFloat = 2
        
        return BoardParams(size: size, blockSize: blockSize, spacing: spacing)
    }
    
    private func boardCell(row: Int, col: Int, params: BoardParams) -> some View {
        let isInBlock = (row / 3 + col / 3) % 2 == 0
        let x = CGFloat(col) * (params.blockSize + params.spacing) + 20
        let y = CGFloat(row) * (params.blockSize + params.spacing) + 20
        let cellKey = "\(row),\(col)"
        let isAnimating = viewModel.animatingCells.contains(cellKey)
        let isEliminating = viewModel.eliminatingLines.contains(row) || viewModel.eliminatingLines.contains(col + 10)
        
        let cellColor = viewModel.board.board[row][col] == 1 ?
            filledCellColor :
            (isInBlock ? emptyBackgroundColor1 : emptyBackgroundColor2)
        
        return RoundedRectangle(cornerRadius: 3)
            .fill(cellColor)
            .frame(width: params.blockSize, height: params.blockSize)
            .scaleEffect(isAnimating ? 0.8 : 1.0)
            .opacity(isEliminating ? 0.3 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isAnimating)
            .animation(.easeInOut(duration: 0.2).repeatCount(3, autoreverses: true), value: isEliminating)
            .position(x: x + params.blockSize/2, y: y + params.blockSize/2)
            .onTapGesture {
                if viewModel.isEditingBoard {
                    viewModel.toggleCell(x: col, y: row)
                }
            }
    }
    
    private var selectedShapesView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("当前选择的形状 (\(viewModel.currentShapes.count)/3)")
                    .font(.headline)
                Spacer()
                if !viewModel.currentShapes.isEmpty {
                    Button(action: { viewModel.clearShapes() }) {
                        Text("清空")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
            }
            
            // 空槽位提示文本
            if viewModel.currentShapes.isEmpty {
                Text("点击下方空槽位选择方块")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack(spacing: 12) {
                ForEach(Array(viewModel.currentShapes.enumerated()), id: \.element.id) { index, shape in
                    VStack {
                        shapePreview(shape: shape)
                        Button(action: { viewModel.removeShape(at: index) }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                    }
                }
                
                // 空槽位 - 点击进入方块库
                ForEach(viewModel.currentShapes.count..<3, id: \.self) { _ in
                    Button(action: { showShapeLibrary = true }) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3), style: StrokeStyle(lineWidth: 2, dash: [5]))
                                .frame(width: 60, height: 60)
                            
                            VStack(spacing: 4) {
                                Image(systemName: "plus.circle")
                                    .font(.title2)
                                    .foregroundColor(.gray.opacity(0.5))
                                
                                Text("选取")
                                    .font(.caption2)
                                    .foregroundColor(.gray.opacity(0.5))
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    private func shapePreview(shape: BlockShape) -> some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let blockSize = size / 6
            let spacing: CGFloat = 1
            
            ZStack {
                ForEach(0..<shape.height, id: \.self) { row in
                    ForEach(0..<shape.width, id: \.self) { col in
                        let index = row * shape.width + col
                        if shape.pattern[index] == 1 {
                            let x = CGFloat(col) * (blockSize + spacing)
                            let y = CGFloat(row) * (blockSize + spacing)
                            
                            RoundedRectangle(cornerRadius: 2)
                                .fill(blockColors[min(shape.category, blockColors.count - 1)])
                                .frame(width: blockSize, height: blockSize)
                                .position(x: x + blockSize/2, y: y + blockSize/2)
                        }
                    }
                }
            }
        }
        .frame(width: 60, height: 60)
    }
    
    private var controlButtons: some View {
        VStack(spacing: 12) {
            if viewModel.gameState == .initial {
                Button(action: { viewModel.startNewGame() }) {
                    Text("开始游戏")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                }
            }
            
            if viewModel.gameState == .selectingShapes {
                Button(action: { viewModel.calculateSolution() }) {
                    Text("开始摆放")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(viewModel.currentShapes.count == 3 ? Color.blue : Color.gray)
                        .cornerRadius(10)
                }
                .disabled(viewModel.currentShapes.count != 3)
                
                Button(action: { viewModel.toggleEditMode() }) {
                    HStack {
                        Image(systemName: viewModel.isEditingBoard ? "checkmark.circle.fill" : "square.and.pencil")
                        Text(viewModel.isEditingBoard ? "完成编辑" : "编辑盘面")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(viewModel.isEditingBoard ? Color.green : Color.orange)
                    .cornerRadius(10)
                }
            }
            
            if viewModel.gameState == .placingShapes {
                if viewModel.pendingElimination {
                    Button(action: { viewModel.performElimination() }) {
                        HStack {
                            Image(systemName: "trash.fill")
                            Text("执行消除")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .cornerRadius(10)
                    }
                } else {
                    Button(action: { viewModel.nextStep() }) {
                        Text(viewModel.currentStepIndex < (viewModel.solution?.steps.count ?? 0) ? "下一步" : "下一轮")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(10)
                    }
                }
            }
            
            if viewModel.gameState != .initial {
                Button(action: { viewModel.resetGame() }) {
                    Text("重新开始")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .cornerRadius(10)
                }
            }
            
            if viewModel.isCalculating {
                ProgressView("计算中...")
                    .padding()
            }
        }
    }
}

struct BlockPuzzleView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            BlockPuzzleView()
        }
    }
}

// 方块库选择视图
struct ShapeLibraryView: View {
    @ObservedObject var viewModel: BlockPuzzleViewModel
    @Binding var isPresented: Bool
    
    let blockColors = [
        Color(red: 0.74, green: 0.66, blue: 0.0),
        Color(red: 0.03, green: 0.76, blue: 0.38),
        Color(red: 0.07, green: 0.59, blue: 1.0),
        Color(red: 0.51, green: 0.51, blue: 1.0),
        Color(red: 0.8, green: 0.61, blue: 0.0),
        Color(red: 0.98, green: 0.32, blue: 0.32)
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("已选择: \(viewModel.currentShapes.count)/3")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    // 直接显示所有方块
                    LazyVGrid(columns: [
                        GridItem(.adaptive(minimum: 70), spacing: 12)
                    ], spacing: 12) {
                        ForEach(ShapeLibrary.shared.shapes) { shape in
                            shapeCell(shape: shape)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("方块库")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        isPresented = false
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        isPresented = false
                    }
                    .disabled(viewModel.currentShapes.count != 3)
                }
            }
        }
    }
    
    private func shapeCell(shape: BlockShape) -> some View {
        let selectedCount = viewModel.currentShapes.filter({ $0.id == shape.id }).count
        
        return VStack {
            shapePreviewForLibrary(shape: shape)
                .frame(height: 60)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(selectedCount > 0 ? Color.blue.opacity(0.2) : Color(.systemGray6))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(selectedCount > 0 ? Color.blue : Color.clear, lineWidth: 2)
                )
                .onTapGesture {
                    if viewModel.currentShapes.count < 3 {
                        viewModel.selectShape(shape)
                    }
                }
            
            if selectedCount > 0 {
                Text("\(selectedCount)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(width: 20, height: 20)
                    .background(Circle().fill(Color.blue))
            }
        }
    }
    
    private func shapePreviewForLibrary(shape: BlockShape) -> some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let blockSize = size / 6
            
            ZStack {
                ForEach(0..<shape.height, id: \.self) { row in
                    ForEach(0..<shape.width, id: \.self) { col in
                        let index = row * shape.width + col
                        if shape.pattern[index] == 1 {
                            ShapeBlockCell(
                                row: row,
                                col: col,
                                shape: shape,
                                blockSize: blockSize,
                                size: size,
                                color: blockColors[min(shape.category, blockColors.count - 1)]
                            )
                        }
                    }
                }
            }
        }
    }
}

// 辅助视图：方块单元格
struct ShapeBlockCell: View {
    let row: Int
    let col: Int
    let shape: BlockShape
    let blockSize: CGFloat
    let size: CGFloat
    let color: Color
    
    var body: some View {
        let spacing: CGFloat = 1
        let x = CGFloat(col) * (blockSize + spacing) + (size - CGFloat(shape.width) * blockSize) / 2
        let y = CGFloat(row) * (blockSize + spacing) + (size - CGFloat(shape.height) * blockSize) / 2
        
        RoundedRectangle(cornerRadius: 2)
            .fill(color)
            .frame(width: blockSize, height: blockSize)
            .position(x: x + blockSize/2, y: y + blockSize/2)
    }
}
