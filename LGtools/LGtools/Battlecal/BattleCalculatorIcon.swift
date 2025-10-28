import SwiftUI

/// 战复计算器自定义图标 - 结合剑和计算器元素
struct BattleCalculatorIcon: View {
    var size: CGFloat = 60
    var color: Color = .accentColor
    
    var body: some View {
        Canvas { context, size in
            let width = size.width
            let height = size.height
            let lineWidth: CGFloat = width * 0.08
            
            // 计算器外框 (左侧)
            let calculatorRect = CGRect(
                x: width * 0.15,
                y: height * 0.25,
                width: width * 0.35,
                height: height * 0.5
            )
            context.stroke(
                Path(roundedRect: calculatorRect, cornerRadius: width * 0.05),
                with: .color(color),
                lineWidth: lineWidth
            )
            
            // 计算器按钮网格 (3x3)
            for row in 0..<3 {
                for col in 0..<2 {
                    let x = calculatorRect.minX + calculatorRect.width * 0.25 + CGFloat(col) * calculatorRect.width * 0.35
                    let y = calculatorRect.minY + calculatorRect.height * 0.25 + CGFloat(row) * calculatorRect.height * 0.25
                    let buttonSize = calculatorRect.width * 0.15
                    
                    context.fill(
                        Path(ellipseIn: CGRect(x: x - buttonSize/2, y: y - buttonSize/2, width: buttonSize, height: buttonSize)),
                        with: .color(color.opacity(0.6))
                    )
                }
            }
            
            // 剑的剑身 (右侧，斜向上)
            let swordStartX = width * 0.55
            let swordStartY = height * 0.75
            let swordEndX = width * 0.85
            let swordEndY = height * 0.25
            
            var swordPath = Path()
            swordPath.move(to: CGPoint(x: swordStartX, y: swordStartY))
            swordPath.addLine(to: CGPoint(x: swordEndX, y: swordEndY))
            context.stroke(swordPath, with: .color(color), lineWidth: lineWidth * 1.2)
            
            // 剑尖（三角形）
            var tipPath = Path()
            let tipLength = height * 0.12
            tipPath.move(to: CGPoint(x: swordEndX, y: swordEndY))
            tipPath.addLine(to: CGPoint(x: swordEndX + tipLength * 0.3, y: swordEndY - tipLength * 0.5))
            tipPath.addLine(to: CGPoint(x: swordEndX - tipLength * 0.3, y: swordEndY + tipLength * 0.5))
            tipPath.closeSubpath()
            context.fill(tipPath, with: .color(color))
            
            // 剑柄护手（十字形）
            let guardCenterX = swordStartX + (swordEndX - swordStartX) * 0.2
            let guardCenterY = swordStartY - (swordStartY - swordEndY) * 0.2
            let guardLength = width * 0.15
            
            var guardPath = Path()
            guardPath.move(to: CGPoint(x: guardCenterX - guardLength/2, y: guardCenterY + guardLength/2))
            guardPath.addLine(to: CGPoint(x: guardCenterX + guardLength/2, y: guardCenterY - guardLength/2))
            context.stroke(guardPath, with: .color(color), lineWidth: lineWidth * 1.3)
            
            // 剑柄底部圆球
            let pommelX = swordStartX - (swordEndX - swordStartX) * 0.05
            let pommelY = swordStartY + (swordStartY - swordEndY) * 0.05
            let pommelSize = width * 0.08
            context.fill(
                Path(ellipseIn: CGRect(x: pommelX - pommelSize/2, y: pommelY - pommelSize/2, width: pommelSize, height: pommelSize)),
                with: .color(color)
            )
        }
        .frame(width: size, height: size)
    }
}

struct BattleCalculatorIcon_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 30) {
            BattleCalculatorIcon(size: 100, color: .blue)
            BattleCalculatorIcon(size: 60, color: .orange)
            BattleCalculatorIcon(size: 40, color: .purple)
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
