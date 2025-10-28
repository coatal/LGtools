import Foundation

// 方块形状定义
struct BlockShape: Identifiable, Hashable {
    let id: Int
    let width: Int
    let height: Int
    let pattern: [Int]  // 1 表示有方块，0 表示空
    let category: Int   // 形状类别（用于颜色分类）
    let score: Int      // 基础分数
    
    var name: String {
        "\(width)x\(height)"
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: BlockShape, rhs: BlockShape) -> Bool {
        lhs.id == rhs.id
    }
}

// 所有可用的方块形状
class ShapeLibrary {
    static let shared = ShapeLibrary()
    
    let shapes: [BlockShape] = [
        // 1x1 到 5x5 直线
        BlockShape(id: 0, width: 2, height: 1, pattern: [1,1], category: 0, score: 2),
        BlockShape(id: 1, width: 3, height: 1, pattern: [1,1,1], category: 0, score: 3),
        BlockShape(id: 2, width: 4, height: 1, pattern: [1,1,1,1], category: 0, score: 4),
        BlockShape(id: 3, width: 5, height: 1, pattern: [1,1,1,1,1], category: 0, score: 5),
        BlockShape(id: 4, width: 1, height: 2, pattern: [1,1], category: 0, score: 2),
        BlockShape(id: 5, width: 1, height: 3, pattern: [1,1,1], category: 0, score: 3),
        BlockShape(id: 6, width: 1, height: 4, pattern: [1,1,1,1], category: 0, score: 4),
        BlockShape(id: 7, width: 1, height: 5, pattern: [1,1,1,1,1], category: 0, score: 5),
        
        // L 形状（3x2）
        BlockShape(id: 8, width: 3, height: 2, pattern: [1,1,1,1,0,0], category: 1, score: 4),
        BlockShape(id: 9, width: 3, height: 2, pattern: [1,1,1,0,0,1], category: 1, score: 4),
        BlockShape(id: 10, width: 3, height: 2, pattern: [1,0,0,1,1,1], category: 1, score: 4),
        BlockShape(id: 11, width: 3, height: 2, pattern: [0,0,1,1,1,1], category: 1, score: 4),
        BlockShape(id: 12, width: 2, height: 3, pattern: [1,1,1,0,1,0], category: 1, score: 4),
        BlockShape(id: 13, width: 2, height: 3, pattern: [1,1,0,1,0,1], category: 1, score: 4),
        BlockShape(id: 14, width: 2, height: 3, pattern: [1,0,1,0,1,1], category: 1, score: 4),
        BlockShape(id: 15, width: 2, height: 3, pattern: [0,1,0,1,1,1], category: 1, score: 4),
        
        // 新增 2x3 和 3x2 满方块
        BlockShape(id: 100, width: 2, height: 3, pattern: [1,1,1,1,1,1], category: 0, score: 6),
        BlockShape(id: 101, width: 3, height: 2, pattern: [1,1,1,1,1,1], category: 0, score: 6),
        
        // T 形状
        BlockShape(id: 16, width: 3, height: 2, pattern: [1,1,1,0,1,0], category: 2, score: 4),
        BlockShape(id: 17, width: 3, height: 2, pattern: [0,1,0,1,1,1], category: 2, score: 4),
        BlockShape(id: 18, width: 2, height: 3, pattern: [1,0,1,1,1,0], category: 2, score: 4),
        BlockShape(id: 19, width: 2, height: 3, pattern: [0,1,1,1,0,1], category: 2, score: 4),
        
        // Z 形状
        BlockShape(id: 20, width: 3, height: 2, pattern: [0,1,1,1,1,0], category: 2, score: 4),
        BlockShape(id: 21, width: 3, height: 2, pattern: [1,1,0,0,1,1], category: 2, score: 4),
        BlockShape(id: 22, width: 2, height: 3, pattern: [1,0,1,1,0,1], category: 2, score: 4),
        BlockShape(id: 23, width: 2, height: 3, pattern: [0,1,1,1,1,0], category: 2, score: 4),
        
        // 2x2 形状
        BlockShape(id: 24, width: 2, height: 2, pattern: [1,1,1,0], category: 0, score: 3),
        BlockShape(id: 25, width: 2, height: 2, pattern: [1,1,0,1], category: 0, score: 3),
        BlockShape(id: 26, width: 2, height: 2, pattern: [1,0,1,1], category: 0, score: 3),
        BlockShape(id: 27, width: 2, height: 2, pattern: [0,1,1,1], category: 0, score: 3),
        BlockShape(id: 28, width: 2, height: 2, pattern: [1,1,1,1], category: 0, score: 4),
        
        // 3x3 L 形状
        BlockShape(id: 29, width: 3, height: 3, pattern: [1,1,1,1,0,0,1,0,0], category: 3, score: 5),
        BlockShape(id: 30, width: 3, height: 3, pattern: [1,1,1,0,0,1,0,0,1], category: 3, score: 5),
        BlockShape(id: 31, width: 3, height: 3, pattern: [1,0,0,1,0,0,1,1,1], category: 3, score: 5),
        BlockShape(id: 32, width: 3, height: 3, pattern: [0,0,1,0,0,1,1,1,1], category: 3, score: 5),
        
        // 3x3 十字和其他形状
        BlockShape(id: 33, width: 3, height: 3, pattern: [0,1,0,1,1,1,0,1,0], category: 5, score: 5),
        BlockShape(id: 34, width: 1, height: 1, pattern: [1], category: 0, score: 1),
        
        // 对角线形状
        BlockShape(id: 35, width: 2, height: 2, pattern: [1,0,0,1], category: 2, score: 2),
        BlockShape(id: 36, width: 2, height: 2, pattern: [0,1,1,0], category: 2, score: 2),
        BlockShape(id: 37, width: 3, height: 3, pattern: [1,0,0,0,1,0,0,0,1], category: 2, score: 3),
        BlockShape(id: 38, width: 3, height: 3, pattern: [0,0,1,0,1,0,1,0,0], category: 3, score: 3),
        
        // 斜4 (1/1/1/1) - 对角线4个方块，两种方向
        BlockShape(id: 106, width: 4, height: 4, pattern: [
            1,0,0,0,
            0,1,0,0,
            0,0,1,0,
            0,0,0,1
        ], category: 2, score: 4),
        BlockShape(id: 107, width: 4, height: 4, pattern: [
            0,0,0,1,
            0,0,1,0,
            0,1,0,0,
            1,0,0,0
        ], category: 2, score: 4),
        
        // 长T (3/3) - 3宽3高的T字形，四种旋转
        BlockShape(id: 108, width: 3, height: 3, pattern: [
            1,1,1,
            0,1,0,
            0,1,0
        ], category: 2, score: 5),
        BlockShape(id: 109, width: 3, height: 3, pattern: [
            0,1,0,
            0,1,0,
            1,1,1
        ], category: 2, score: 5),
        BlockShape(id: 110, width: 3, height: 3, pattern: [
            0,0,1,
            1,1,1,
            0,0,1
        ], category: 2, score: 5),
        BlockShape(id: 111, width: 3, height: 3, pattern: [
            1,0,0,
            1,1,1,
            1,0,0
        ], category: 2, score: 5),
        
        // 长7 (2/4) - 2宽4高的7字形，8种
        BlockShape(id: 112, width: 2, height: 4, pattern: [
            1,0,
            1,0,
            1,0,
            1,1
        ], category: 1, score: 5),
        BlockShape(id: 113, width: 2, height: 4, pattern: [
            0,1,
            0,1,
            0,1,
            1,1
        ], category: 1, score: 5),
        BlockShape(id: 114, width: 2, height: 4, pattern: [
            1,1,
            1,0,
            1,0,
            1,0
        ], category: 1, score: 5),
        BlockShape(id: 115, width: 2, height: 4, pattern: [
            1,1,
            0,1,
            0,1,
            0,1
        ], category: 1, score: 5),
        BlockShape(id: 116, width: 4, height: 2, pattern: [
            1,1,1,1,
            1,0,0,0
        ], category: 1, score: 5),
        BlockShape(id: 117, width: 4, height: 2, pattern: [
            1,1,1,1,
            0,0,0,1
        ], category: 1, score: 5),
        BlockShape(id: 118, width: 4, height: 2, pattern: [
            1,0,0,0,
            1,1,1,1
        ], category: 1, score: 5),
        BlockShape(id: 119, width: 4, height: 2, pattern: [
            0,0,0,1,
            1,1,1,1
        ], category: 1, score: 5),
        
        // U字形 (2/3, 1_1/3) - 2宽3高，顶部两个底部一排，四种
        BlockShape(id: 120, width: 2, height: 3, pattern: [
            1,1,
            1,0,
            1,1
        ], category: 4, score: 5),
        BlockShape(id: 121, width: 2, height: 3, pattern: [
            1,1,
            0,1,
            1,1
        ], category: 4, score: 5),
        BlockShape(id: 122, width: 3, height: 2, pattern: [
            1,0,1,
            1,1,1
        ], category: 4, score: 5),
        BlockShape(id: 123, width: 3, height: 2, pattern: [
            1,1,1,
            1,0,1
        ], category: 4, score: 5),
        
        // 长Z (3x3) - Z字形，四种旋转
        // 横向长Z (左高右低)
        BlockShape(id: 124, width: 3, height: 3, pattern: [
            1,1,0,
            0,1,0,
            0,1,1
        ], category: 3, score: 5),
        // 横向长Z (右高左低)
        BlockShape(id: 125, width: 3, height: 3, pattern: [
            0,1,1,
            0,1,0,
            1,1,0
        ], category: 3, score: 5),
        // 纵向长Z (上左下右)
        BlockShape(id: 126, width: 3, height: 3, pattern: [
            1,0,0,
            1,1,1,
            0,0,1
        ], category: 3, score: 5),
        // 纵向长Z (上右下左)
        BlockShape(id: 127, width: 3, height: 3, pattern: [
            0,0,1,
            1,1,1,
            1,0,0
        ], category: 3, score: 5),
    ]
    
    // 根据权重随机选择形状
    func getRandomShapes(count: Int = 3) -> [BlockShape] {
        var result: [BlockShape] = []
        for _ in 0..<count {
            let randomShape = shapes.randomElement()!
            result.append(randomShape)
        }
        return result
    }
}
