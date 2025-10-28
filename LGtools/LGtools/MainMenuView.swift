import SwiftUI

struct MainMenuView: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // App header
                    VStack(spacing: 8) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.accentColor)
                        
                        Text("龙谷工具箱")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        //Text("Rate of Earth Utilities")
                            //.font(.subheadline)
                           // .foregroundColor(.secondary)
                    }
                    .padding(.top, 40)
                    .padding(.bottom, 20)
                    
                    // Feature cards
                    VStack(spacing: 16) {
                        // 战复计算器
                        NavigationLink(destination: BattleCalculatorView()) {
                            FeatureCardWithCustomIcon(
                                customIcon: BattleCalculatorIcon(size: 28, color: .blue),
                                title: "战复计算器",
                                description: "快速计算训练时间、数量和战力",
                                color: .blue
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        // 方块拼图求解器
                        NavigationLink(destination: BlockPuzzleView()) {
                            FeatureCard(
                                icon: "square.grid.3x3.fill",
                                title: "方块拼图求解器",
                                description: "自动计算最优放置方案",
                                color: .green
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        // 未来功能占位
                        FeatureCard(
                            icon: "map.fill",
                            title: "更多功能",
                            description: "敬请期待...",
                            color: .gray,
                            isDisabled: true
                        )
                        
                        FeatureCard(
                            icon: "chart.bar.fill",
                            title: "数据分析",
                            description: "敬请期待...",
                            color: .gray,
                            isDisabled: true
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                    
                    // Footer
                    Text("Version 1.0.0")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .padding(.bottom, 20)
                }
            }
            .navigationBarHidden(true)
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

// Feature card component
struct FeatureCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    var isDisabled: Bool = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 60, height: 60)
                
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(color)
            }
            
            // Text content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(isDisabled ? .gray : .primary)
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            // Arrow indicator
            if !isDisabled {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: Color.black.opacity(isDisabled ? 0 : 0.05), radius: 8, x: 0, y: 2)
        )
        .opacity(isDisabled ? 0.6 : 1.0)
    }
}

// Feature card with custom icon
struct FeatureCardWithCustomIcon<Icon: View>: View {
    let customIcon: Icon
    let title: String
    let description: String
    let color: Color
    var isDisabled: Bool = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Custom Icon
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 60, height: 60)
                
                customIcon
            }
            
            // Text content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(isDisabled ? .gray : .primary)
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            // Arrow indicator
            if !isDisabled {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: Color.black.opacity(isDisabled ? 0 : 0.05), radius: 8, x: 0, y: 2)
        )
        .opacity(isDisabled ? 0.6 : 1.0)
    }
}

struct MainMenuView_Previews: PreviewProvider {
    static var previews: some View {
        MainMenuView()
    }
}
