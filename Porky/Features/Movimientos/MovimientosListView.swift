import SwiftUI
import SwiftData
import SharedKit

private let oldestTransactionDescriptor: FetchDescriptor<SharedKit.Transaction> = {
    var d = FetchDescriptor<SharedKit.Transaction>(sortBy: [SortDescriptor(\.date, order: .forward)])
    d.fetchLimit = 1
    return d
}()

struct MovimientosListView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var context

    @Query(oldestTransactionDescriptor) private var oldest: [SharedKit.Transaction]
    @State private var filter = TransactionFilter()
    @State private var monthsBack = 1
    @State private var didInitWindow = false
    @State private var showingForm = false
    @State private var showingFilters = false
    @State private var editing: SharedKit.Transaction?
    @State private var confirming: SharedKit.PendingRecurrence?
    @State private var displayedMonth = Calendar.current.startOfMonth(for: .now)
    @State private var selectedDay: Date?

    @Query(sort: \SharedKit.Category.name) private var categories: [SharedKit.Category]

    private var activeFilterLabel: String? {
        guard let id = filter.categoryID,
              let cat = categories.first(where: { $0.id == id }) else { return nil }
        return cat.name
    }

    private func clearFilter() {
        filter = TransactionFilter()
        selectedDay = nil
    }

    private var lowerBound: Date? {
        filter.isEmpty ? MovimientosWindow.lowerBound(today: .now, monthsBack: monthsBack) : nil
    }

    private var hasMore: Bool {
        guard filter.isEmpty,
              let oldestDate = oldest.first?.date,
              let lb = lowerBound else { return false }
        return oldestDate < lb
    }

    private func selectDay(_ day: Date) {
        let cal = Calendar.current
        let start = cal.startOfDay(for: day)
        if let sel = selectedDay, cal.isDate(sel, inSameDayAs: day) {
            selectedDay = nil
            filter.dateRange = nil
        } else {
            selectedDay = start
            let end = cal.date(byAdding: DateComponents(day: 1, second: -1), to: start) ?? start
            filter.dateRange = start...end
        }
    }

    private func loadMore() {
        // `hasMore` es la única cota necesaria: deja de avanzar al llegar al
        // movimiento más antiguo. Si el mes mostrado es escaso, la ventana
        // crece sola hasta llenar la pantalla (centinela / .task de la subvista).
        guard hasMore else { return }
        monthsBack += 1
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 10) {
                MovimientosHeader(
                    filterActive: !filter.isEmpty,
                    onFilters: { showingFilters = true },
                    onAdd: { showingForm = true }
                )
                SearchField(text: $filter.searchText)
                CalendarHeaderData(
                    month: $displayedMonth,
                    selectedDay: selectedDay,
                    onSelectDay: selectDay
                )
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                if let label = activeFilterLabel {
                    ActiveFilterChip(label: label, onClear: clearFilter)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 78)
            .padding(.bottom, 8)

            PendingRecurrenceSection(onConfirm: { confirming = $0 })
                .padding(.horizontal, 20)
                .padding(.bottom, 8)

            MovimientosList(
                lowerBound: lowerBound,
                filter: filter,
                hasMore: hasMore,
                onReachedEnd: loadMore,
                onEdit: { editing = $0 }
            )
        }
        .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 84) }
        .sheet(isPresented: $showingForm) { TransactionFormView(transaction: nil) }
        .sheet(item: $editing) { tx in TransactionFormView(transaction: tx) }
        .sheet(isPresented: $showingFilters) { FiltersView(filter: $filter) }
        .sheet(item: $confirming) { pending in
            TransactionFormView(
                transaction: nil,
                prefill: TransactionDraft(type: pending.type, amount: pending.amount,
                                          category: pending.category, account: pending.account,
                                          date: pending.dueDate, note: pending.note),
                onSaved: {
                    context.delete(pending)
                    try? context.save()
                }
            )
        }
        .onAppear {
            if !didInitWindow {
                monthsBack = MovimientosWindow.initialMonthsBack(today: .now)
                didInitWindow = true
            }
        }
        .onChange(of: filter) { _, _ in
            monthsBack = MovimientosWindow.initialMonthsBack(today: .now)
            if filter.dateRange == nil { selectedDay = nil }
        }
        .onChange(of: displayedMonth) { _, _ in
            selectedDay = nil
            filter.dateRange = nil
        }
        .onChange(of: appState.requestedFilter) { _, nuevo in
            guard let nuevo else { return }
            filter = nuevo
            selectedDay = nuevo.dateRange?.lowerBound
            appState.requestedFilter = nil
        }
    }
}

private struct MovimientosList: View {
    @Environment(\.modelContext) private var context
    let lowerBound: Date?
    let filter: TransactionFilter
    let hasMore: Bool
    let onReachedEnd: () -> Void
    let onEdit: (SharedKit.Transaction) -> Void

    @Query private var transactions: [SharedKit.Transaction]

    init(lowerBound: Date?,
         filter: TransactionFilter,
         hasMore: Bool,
         onReachedEnd: @escaping () -> Void,
         onEdit: @escaping (SharedKit.Transaction) -> Void) {
        self.lowerBound = lowerBound
        self.filter = filter
        self.hasMore = hasMore
        self.onReachedEnd = onReachedEnd
        self.onEdit = onEdit
        if let lowerBound {
            _transactions = Query(
                filter: #Predicate<SharedKit.Transaction> { $0.date >= lowerBound },
                sort: \SharedKit.Transaction.date, order: .reverse
            )
        } else {
            _transactions = Query(sort: \SharedKit.Transaction.date, order: .reverse)
        }
    }

    private var groups: [DayGroup<SharedKit.Transaction>] {
        PorkySignpost.measure("MovFilter") {
            let filtered = transactions.filter {
                filter.matches(
                    type: $0.type,
                    categoryID: $0.category?.id,
                    accountID: $0.account?.id,
                    tagIDs: $0.tags.map(\.id),
                    note: $0.note,
                    date: $0.date
                )
            }
            return TransactionGrouping.byDay(filtered)
        }
    }

    var body: some View {
        let groups = self.groups
        Group {
            if groups.isEmpty {
                VStack(spacing: 12) {
                    Text("🗂️").font(.system(size: 44)).accessibilityHidden(true)
                    Text(filter.isEmpty ? "Aún no hay movimientos" : "Sin resultados para este filtro")
                        .font(.system(size: 15))
                        .foregroundStyle(Theme.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .task(id: lowerBound) {
                    if hasMore { onReachedEnd() }
                }
            } else {
                List {
                    ForEach(groups) { group in
                        Section {
                            ForEach(group.items) { tx in
                                Button { onEdit(tx) } label: { TransactionRow(transaction: tx) }
                                    .buttonStyle(.plain)
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                            }
                            .onDelete { offsets in delete(in: group, at: offsets) }
                        } header: {
                            DayHeader(day: group.day, net: group.net)
                        }
                    }
                    if hasMore {
                        HStack { Spacer(); ProgressView().tint(Theme.green); Spacer() }
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .onAppear { onReachedEnd() }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .scrollDismissesKeyboard(.interactively)
            }
        }
    }

    private func delete(in group: DayGroup<SharedKit.Transaction>, at offsets: IndexSet) {
        for index in offsets { context.delete(group.items[index]) }
        try? context.save()
    }
}

private struct DayHeader: View {
    let day: Date
    let net: Decimal

    var body: some View {
        HStack {
            Text(day, format: .dateTime.weekday(.wide).day().month())
                .textCase(.uppercase)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.textSecondary)
            Spacer()
            AmountText(amount: net, signed: true)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(net >= 0 ? Theme.green : Theme.coral)
        }
    }
}

/// Calcula la actividad por día del mes mostrado (puntos) y dibuja la `CalendarHeader`.
private struct CalendarHeaderData: View {
    @Binding var month: Date
    let selectedDay: Date?
    let onSelectDay: (Date) -> Void

    @Query private var transactions: [SharedKit.Transaction]

    init(month: Binding<Date>, selectedDay: Date?, onSelectDay: @escaping (Date) -> Void) {
        self._month = month
        self.selectedDay = selectedDay
        self.onSelectDay = onSelectDay
        let cal = Calendar.current
        let m = month.wrappedValue
        let start = cal.dateInterval(of: .month, for: m)?.start ?? m
        let end = cal.date(byAdding: .month, value: 1, to: start) ?? start
        _transactions = Query(
            filter: #Predicate<SharedKit.Transaction> { $0.date >= start && $0.date < end },
            sort: \SharedKit.Transaction.date
        )
    }

    private var activityByDay: [Date: DayActivity] {
        let snaps = transactions.map(\.snapshot)
        let act = CalendarMonth.activity(forMonth: month, transactions: snaps)
        return Dictionary(act.map { ($0.day, $0) }, uniquingKeysWith: { a, _ in a })
    }

    var body: some View {
        CalendarHeader(
            month: $month,
            activityByDay: activityByDay,
            selectedDay: selectedDay,
            onSelectDay: onSelectDay
        )
    }
}

private struct SearchField: View {
    @Binding var text: String
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Theme.textSecondary)
            TextField("", text: $text, prompt: Text("Buscar en notas").foregroundStyle(Theme.textSecondary))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .foregroundStyle(Theme.textPrimary)
                .focused($focused)
                .submitLabel(.search)
                .onSubmit { focused = false }
            if !text.isEmpty {
                Button { text = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Theme.textSecondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Borrar búsqueda")
            }
        }
        .font(.system(size: 14))
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .glassCard(cornerRadius: 12)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Hecho") { focused = false }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.green)
            }
        }
    }
}
