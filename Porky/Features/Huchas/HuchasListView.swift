import SwiftUI
import SwiftData
import SharedKit

struct HuchasListView: View {
    @Query(sort: \SharedKit.SavingsGoal.name) private var goals: [SharedKit.SavingsGoal]
    @State private var showingForm = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                header
                if goals.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(goals) { goal in
                                NavigationLink(destination: SavingsGoalDetailView(goal: goal)) {
                                    SavingsGoalCard(goal: goal)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 12)
                    }
                    .scrollIndicators(.hidden)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 84) }
            .sheet(isPresented: $showingForm) {
                SavingsGoalFormView(goal: nil)
            }
        }
    }

    private var header: some View {
        HStack {
            Text("Huchas")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            Button { showingForm = true } label: {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Theme.bg)
                    .frame(width: 34, height: 34)
                    .background(Theme.green, in: Circle())
                    .shadow(color: Theme.green.opacity(0.35), radius: 6, x: 0, y: 4)
            }
            .buttonStyle(PressableScale(scale: 0.9))
            .accessibilityLabel("Nueva hucha")
        }
        .padding(.horizontal, 20)
        .padding(.top, 78)
        .padding(.bottom, 8)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Text("🐷").font(.system(size: 44)).accessibilityHidden(true)
            Text("Aún no hay huchas")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
            Text("Pulsa + para crear tu primer objetivo de ahorro.")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 40)
    }
}
