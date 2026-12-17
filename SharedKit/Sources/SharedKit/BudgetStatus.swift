import Foundation

/// Estado de un tope según cuánto se ha gastado respecto al límite.
/// Umbrales fijos: ok < 80 %, warning 80–<100 %, over ≥ 100 %.
public enum BudgetState: Sendable {
    case ok, warning, over
}

/// Progreso de una categoría respecto a su tope mensual.
public struct BudgetProgress: Equatable, Sendable, Identifiable {
    public let categoryID: UUID
    public let limit: Decimal
    public let spent: Decimal

    public init(categoryID: UUID, limit: Decimal, spent: Decimal) {
        self.categoryID = categoryID
        self.limit = limit
        self.spent = spent
    }

    public var id: UUID { categoryID }

    /// Restante del tope. Puede ser negativo si ya se superó.
    public var remaining: Decimal { limit - spent }

    /// Fracción gastada (0 si el tope no es positivo). No se satura: la UI hace el clamp.
    public var fraction: Double {
        guard limit > 0 else { return 0 }
        return (spent as NSDecimalNumber).doubleValue / (limit as NSDecimalNumber).doubleValue
    }

    public var state: BudgetState { BudgetCalculator.state(fraction: fraction) }
}

public enum BudgetCalculator {
    /// Estado a partir de la fracción gastada. Umbrales fijos 0.8 / 1.0.
    public static func state(fraction: Double) -> BudgetState {
        if fraction >= 1.0 { return .over }
        if fraction >= 0.8 { return .warning }
        return .ok
    }

    /// Cruza el gasto por categoría con los topes. Ignora topes no positivos;
    /// usa gasto 0 cuando la categoría con tope no tiene movimientos.
    public static func progresses(spentByCategory: [UUID: Decimal],
                                  limits: [UUID: Decimal]) -> [BudgetProgress] {
        limits.compactMap { id, limit in
            guard limit > 0 else { return nil }
            return BudgetProgress(categoryID: id, limit: limit, spent: spentByCategory[id] ?? 0)
        }
    }

    /// Estado resultante de sumar `adding` al gasto actual, dado un tope.
    public static func projectedState(currentSpent: Decimal, limit: Decimal, adding: Decimal) -> BudgetState {
        guard limit > 0 else { return .ok }
        let total = currentSpent + adding
        let fraction = (total as NSDecimalNumber).doubleValue / (limit as NSDecimalNumber).doubleValue
        return state(fraction: fraction)
    }
}
