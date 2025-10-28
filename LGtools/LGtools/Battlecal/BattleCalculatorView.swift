import SwiftUI

struct BattleCalculatorView: View {
    @StateObject private var viewModel = CalculatorViewModel()
    @FocusState private var focusedField: Field?
    @State private var showBonusTip = false
    
    enum Field: Hashable {
        case inputTime, inputCount, inputPower, customBonus
    }
    
    var body: some View {
        GeometryReader { geometry in
            let isLandscape = geometry.size.width > geometry.size.height
            
            ScrollView {
                VStack(spacing: 20) {
                    // 顶部结果卡片
                    resultCard
                    
                    // 模式选择
                    modeSelector
                    
                    // 主要内容区
                    if isLandscape && UIDevice.current.userInterfaceIdiom == .pad {
                        // iPad横屏: 左右分栏
                        HStack(alignment: .top, spacing: 16) {
                            inputSection
                                .frame(maxWidth: .infinity)
                            
                            VStack(spacing: 16) {
                                soldierCard
                                buffsCard
                            }
                            .frame(maxWidth: .infinity)
                        }
                    } else {
                        // iPhone/iPad竖屏: 纵向堆叠
                        VStack(spacing: 16) {
                            inputSection
                            soldierCard
                            buffsCard
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle("战复计算器")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("完成") {
                    focusedField = nil
                }
            }
        }
        .onChange(of: viewModel.inputTime) { _ in viewModel.calculate() }
        .onChange(of: viewModel.inputCount) { _ in viewModel.calculate() }
        .onChange(of: viewModel.inputPower) { _ in viewModel.calculate() }
        .onChange(of: viewModel.selectedSoldier) { _ in viewModel.calculate() }
        .onChange(of: viewModel.buffs) { _ in viewModel.calculate() }
        .onChange(of: viewModel.customBonusPercent) { _ in viewModel.calculate() }
    }
    
    // MARK: - 结果卡片
    private var resultCard: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(.blue)
                Text("计算结果")
                    .font(.headline)
                Spacer()
            }
            
            HStack(spacing: 20) {
                resultItem(
                    icon: "clock.fill",
                    title: "时间",
                    value: formatTime(viewModel.resultTime),
                    color: .orange,
                    show: viewModel.selectedMode != .timeBasedCalculation
                )
                
                Divider()
                
                resultItem(
                    icon: "person.2.fill",
                    title: "数量",
                    value: formatNumber(viewModel.resultCount),
                    color: .green,
                    show: viewModel.selectedMode != .countBasedCalculation
                )
                
                Divider()
                
                resultItem(
                    icon: "bolt.fill",
                    title: "战力",
                    value: formatPower(viewModel.resultPower),
                    color: .red,
                    show: viewModel.selectedMode != .powerBasedCalculation
                )
            }
            .frame(height: 80)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
    
    private func resultItem(icon: String, title: String, value: String, color: Color, show: Bool) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(show ? color : .gray.opacity(0.3))
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundColor(show ? .primary : .gray.opacity(0.3))
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .opacity(show ? 1.0 : 0.4)
    }
    
    // MARK: - 模式选择器
    private var modeSelector: some View {
        HStack(spacing: 12) {
            modeButton(
                title: "时间计算",
                icon: "clock.fill",
                mode: .timeBasedCalculation
            )
            
            modeButton(
                title: "数量计算",
                icon: "person.2.fill",
                mode: .countBasedCalculation
            )
            
            modeButton(
                title: "战力计算",
                icon: "bolt.fill",
                mode: .powerBasedCalculation
            )
        }
    }
    
    private func modeButton(title: String, icon: String, mode: CalculationMode) -> some View {
        let isSelected = viewModel.selectedMode == mode
        
        return Button(action: {
            withAnimation(.spring(response: 0.3)) {
                viewModel.selectedMode = mode
            }
        }) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title3)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(isSelected ? .semibold : .regular)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.blue : Color(.tertiarySystemGroupedBackground))
            )
            .foregroundColor(isSelected ? .white : .primary)
        }
    }
    
    // MARK: - 输入区域
    private var inputSection: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "pencil.circle.fill")
                    .foregroundColor(.blue)
                Text("输入参数")
                    .font(.headline)
                Spacer()
            }
            
            VStack(spacing: 12) {
                switch viewModel.selectedMode {
                case .timeBasedCalculation:
                    inputField(
                        icon: "clock",
                        title: "训练时间",
                        value: $viewModel.inputTime,
                        field: .inputTime,
                        unit: "小时"
                    )
                    
                case .countBasedCalculation:
                    inputField(
                        icon: "person.2",
                        title: "训练数量",
                        value: $viewModel.inputCount,
                        field: .inputCount,
                        unit: "个"
                    )
                    
                case .powerBasedCalculation:
                    inputField(
                        icon: "bolt",
                        title: "目标战力",
                        value: $viewModel.inputPower,
                        field: .inputPower,
                        unit: "万"
                    )
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
    
    private func inputField(
        icon: String,
        title: String,
        value: Binding<Double>,
        field: Field,
        unit: String
    ) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 24)
            
            Text(title)
                .font(.subheadline)
            
            Spacer()
            
            TextField("0", value: value, format: .number)
                .focused($focusedField, equals: field)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .font(.body)
                .frame(width: 100)
                .padding(8)
                .background(Color(.tertiarySystemGroupedBackground))
                .cornerRadius(8)
            
            Text(unit)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(width: 40, alignment: .leading)
        }
        .padding(.vertical, 4)
    }
    
    // MARK: - 兵阶选择
    private var soldierCard: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "shield.fill")
                    .foregroundColor(.blue)
                Text("兵阶")
                    .font(.headline)
                Spacer()
            }
            
            Picker("兵阶", selection: $viewModel.selectedSoldier) {
                ForEach(SoldierType.defaultSoldiers) { soldier in
                    HStack {
                        Text(soldier.name)
                        Spacer()
                        Text("\(Int(soldier.trainTime))秒 · \(Int(soldier.combatPower))战力")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .tag(soldier)
                }
            }
            .pickerStyle(.menu)
            .padding(12)
            .background(Color(.tertiarySystemGroupedBackground))
            .cornerRadius(10)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
    
    // MARK: - 加成道具
    private var buffsCard: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(.blue)
                Text("加成道具")
                    .font(.headline)
                Spacer()
                
                let totalBonus = viewModel.buffs.filter { $0.isSelected }.reduce(0.0) { $0 + $1.percent } + (viewModel.customBonusPercent / 100.0)
                Text("+\(Int(totalBonus * 100))%")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
            }
            
            VStack(spacing: 8) {
                ForEach($viewModel.buffs) { $buff in
                    Toggle(isOn: $buff.isSelected) {
                        Text(buff.name)
                            .font(.subheadline)
                    }
                    .toggleStyle(SwitchToggleStyle(tint: .blue))
                }
                
                Divider()
                
                HStack {
                    Text("当前加成")
                        .font(.subheadline)
                    
                    Group {
                        if UIDevice.current.userInterfaceIdiom == .pad {
                            // iPad: 使用 popover
                            Button(action: {
                                showBonusTip.toggle()
                            }) {
                                Image(systemName: "questionmark.circle")
                                    .font(.subheadline)
                                    .foregroundColor(.blue)
                            }
                            .popover(isPresented: $showBonusTip) {
                                tipContent
                            }
                        } else {
                            // iPhone: 使用 sheet
                            Button(action: {
                                showBonusTip.toggle()
                            }) {
                                Image(systemName: "questionmark.circle")
                                    .font(.subheadline)
                                    .foregroundColor(.blue)
                            }
                            .sheet(isPresented: $showBonusTip) {
                                tipContent
                                    .presentationDetents([.height(300)])
                                    .presentationDragIndicator(.visible)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    TextField("0", value: $viewModel.customBonusPercent, format: .number)
                        .focused($focusedField, equals: .customBonus)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .font(.body)
                        .frame(width: 80)
                        .padding(8)
                        .background(Color(.tertiarySystemGroupedBackground))
                        .cornerRadius(8)
                    
                    Text("%")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
    
    // MARK: - 辅助函数
    private func formatTime(_ hours: Double) -> String {
        if hours == 0 {
            return "-"
        }
        if hours >= 10000 {
            return String(format: "%.1f万小时", hours / 10000)
        } else {
            return String(format: "%.1f小时", hours)
        }
    }
    
    private func formatNumber(_ number: Double) -> String {
        if number == 0 {
            return "-"
        }
        if number >= 10000 {
            return String(format: "%.1f万", number / 10000)
        } else {
            return String(format: "%.0f", number)
        }
    }
    
    private func formatPower(_ power: Double) -> String {
        if power == 0 {
            return "-"
        }
        if power >= 10000 {
            return String(format: "%.2f亿", power / 10000)
        } else {
            return String(format: "%.1f万", power)
        }
    }
    
    private var tipContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("当前加成说明")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 10) {
                Label("查看加成路径", systemImage: "info.circle.fill")
                    .font(.subheadline)
                    .foregroundColor(.blue)
                
                Text("头像 → 领主强化信息 → 战备强化 → 训练速度")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .padding(.leading, 28)
            }
            
            Divider()
            
            VStack(alignment: .leading, spacing: 10) {
                Label("注意事项", systemImage: "exclamationmark.triangle.fill")
                    .font(.subheadline)
                    .foregroundColor(.orange)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("• 请减去与上方已选项重复的部分")
                        .font(.body)
                        .foregroundColor(.secondary)
                    
                    Text("• 或不勾选上方重复项，直接输入总加成")
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                .padding(.leading, 28)
            }
        }
        .padding()
    }
}

struct BattleCalculatorView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            BattleCalculatorView()
        }
    }
}
