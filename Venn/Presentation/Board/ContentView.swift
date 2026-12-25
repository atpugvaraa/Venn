import SwiftUI

enum ExpandState: Equatable {
    case collapsed
    case partial
    case full
}

struct ContentView: View {
    @Bindable var board: BoardViewModel
    
    @State private var expansionState: ExpandState = .collapsed
    @State private var showAddTaskSheet = false
    @State private var showInfo = false
    @State private var taskToComplete: TaskItem?
    @State private var taskToEdit: TaskItem?
    /// Yes answers so far for the task being added.
    @State private var draftMask = 0
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        ZStack {
            Color.ground.ignoresSafeArea()
            
            GeometryReader { screen in
                panels(topInset: screen.safeAreaInsets.top)
                    .ignoresSafeArea()
            }
            
            infoButton
        }
        .ignoresSafeArea(.keyboard)
        .sensoryFeedback(.impact, trigger: expansionState)
        .animation(.smooth, value: expansionState)
        .sheet(isPresented: $showAddTaskSheet, onDismiss: { draftMask = 0 }) {
            AddTaskSheet(onDraft: { draftMask = $0.regionMask }) { task in
                board.add(task)
                showAddTaskSheet = false
            }
            .presentationDetents([dynamicTypeSize.isAccessibilitySize ? .large : .height(280)])
            .presentationCornerRadius(50)
        }
        .sheet(item: $taskToEdit) { task in
            EditTaskView(task: task) { board.update($0) }
        }
        .sheet(isPresented: $showInfo) {
            InfoView()
        }
        .fullScreenCover(isPresented: $board.showOnboarding) {
            OnboardingView { board.finishOnboarding(adding: $0) }
        }
        .alert("Task Completed?",
               isPresented: Binding(get: {
            taskToComplete != nil
        }, set: { _ in
            taskToComplete = nil
        }), presenting: taskToComplete) { task in
            Button("Yes") {
                withAnimation(.smooth) {
                    board.remove(task)
                }
            }
            
            Button("No", role: .cancel) {
                
            }
        } message: { task in
            Text("\(task.task)\n\(task.summary)")
        }
    }
    
    /// The diagram card on top, the list under it, and the button floating over both.
    private func panels(topInset: CGFloat) -> some View {
        return ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                diagram(topInset: topInset)
                
                if expansionState == .full {
                    AllTasksView(
                        tasks: board.tasks,
                        onComplete: { taskToComplete = $0 },
                        onEdit: { taskToEdit = $0 },
                        onDelete: { task in withAnimation(.smooth) { board.remove(task) } }
                    )
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                
                // Room for the button once it's a capsule.
                Color.clear
                    .frame(height: expansionState == .collapsed ? 0 : 100)
            }
            
            AddTaskButton(isExpanded: expansionState != .collapsed) {
                if expansionState == .collapsed {
                    expansionState = .partial
                } else {
                    showAddTaskSheet = true
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 28)
            .gesture(stateGesture)
            .accessibilityAction(named: "Show task list") { expansionState = .full }
            .accessibilityAction(named: "Hide task list") { expansionState = .partial }
        }
    }
    
    private func diagram(topInset: CGFloat) -> some View {
        GeometryReader { geo in
            // With the list open there is less height: fit everything below the status bar.
            let isFull = expansionState == .full
            let inset = isFull ? topInset : 0
            let scale = isFull ? min(1, (geo.size.height - inset) / 480) : 1
            
            VennDiagram(tasks: board.tasks, yesMask: draftMask) { task in
                taskToComplete = task
            }
            .frame(width: geo.size.width, height: isFull ? 480 : geo.size.height)
            .scaleEffect(scale)
            .position(x: geo.size.width / 2, y: inset + (geo.size.height - inset) / 2)
        }
        .frame(minHeight: 420)
        .background(WaterView())
        .clipShape(RoundedRectangle(cornerRadius: 50, style: .continuous))
        .contentShape(.rect)
        .gesture(stateGesture)
    }
    
    private var infoButton: some View {
        Button {
            showInfo = true
        } label: {
            Image(systemName: "info")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.ink)
                .frame(width: 44, height: 44)
                .contentShape(Circle())
                .glassControl(.water.opacity(0.35), in: Circle())
        }
        .buttonStyle(.plain)
        .padding(.trailing, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
        .accessibilityLabel("About Venn")
    }
    
    private var stateGesture: some Gesture {
        DragGesture(minimumDistance: 24)
            .onEnded { value in
                switch expansionState {
                case .collapsed:
                    if value.translation.height < 0 {
                        expansionState = .partial
                    }
                case .partial:
                    if !board.tasks.isEmpty && value.translation.height < 0 {
                        expansionState = .full
                    } else {
                        expansionState = .collapsed
                    }
                case .full:
                    if value.translation.height > 0 {
                        expansionState = .partial
                    }
                }
            }
    }
}

#Preview {
    ContentView(board: BoardViewModel(repository: FileTaskRepository()))
}
