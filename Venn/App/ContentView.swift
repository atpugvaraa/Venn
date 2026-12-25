import SwiftUI

struct ContentView: View {
    @State private var showTaskList = false
    @State private var showAddTaskSheet = false
    @State private var showInfo = false
    
    @State private var tasks: [TaskItem] = .load()
    @State private var taskToComplete: TaskItem?
    @State private var taskToEdit: TaskItem?
    
    var body: some View {
        VStack(spacing: 0) {
            diagram
            
            if showTaskList {
                AllTasksView(tasks: $tasks, onComplete: { taskToComplete = $0 }, onEdit: { taskToEdit = $0 })
                    .frame(maxHeight: .infinity)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            
            bottomBar
        }
        .sensoryFeedback(.impact, trigger: showTaskList)
        .animation(.smooth, value: showTaskList)
        .onChange(of: tasks) {
            tasks.save()
        }
        .sheet(isPresented: $showAddTaskSheet) {
            AddTaskSheet(showAddTaskSheet: $showAddTaskSheet) { task in
                tasks.append(task)
            }
            .presentationDetents([.height(320), .large])
            .presentationCornerRadius(50)
        }
        .sheet(item: $taskToEdit) { task in
            EditTaskView(task: task) { edited in
                if let index = tasks.firstIndex(where: { $0.id == edited.id }) {
                    tasks[index] = edited
                }
            }
        }
        .sheet(isPresented: $showInfo) {
            InfoView()
        }
        .alert("Task Completed?",
               isPresented: Binding(get: {
            taskToComplete != nil
        }, set: { _ in
            taskToComplete = nil
        }), presenting: taskToComplete) { task in
            Button("Yes") {
                withAnimation(.smooth) {
                    tasks.removeAll(where: { item in
                        item.id == task.id
                    })
                }
            }
            
            Button("No", role: .cancel) {
                
            }
        } message: { task in
            Text(task.task)
        }
    }
    
    var diagram: some View {
        VennDiagram(tasks: tasks) { task in
            taskToComplete = task
        }
        .overlay(alignment: .bottom) {
            if tasks.isEmpty && !showTaskList {
                Text("Add a task and answer four questions\nto see where it lands.")
                    .multilineTextAlignment(.center)
                    .font(.callout)
                    .padding()
            }
        }
        .overlay(alignment: .topTrailing) {
            Button {
                showInfo = true
            } label: {
                Image(systemName: "info.circle")
                    .font(.title2)
                    .frame(width: 44, height: 44)
            }
            .tint(.white)
            .padding(.trailing, 8)
            .accessibilityLabel("About Venn")
        }
        .contentShape(.rect)
        .gesture(listGesture)
        .background(.blue.opacity(0.5), ignoresSafeAreaEdges: .top)
    }
    
    var bottomBar: some View {
        HStack {
            Button {
                showTaskList.toggle()
            } label: {
                Image(systemName: showTaskList ? "chevron.down" : "list.bullet")
                    .font(.title2)
                    .frame(width: 56, height: 56)
                    .contentShape(.rect)
            }
            .tint(.primary)
            .accessibilityLabel(showTaskList ? "Hide task list" : "Show task list")
            
            AddTaskButton(showAddTaskSheet: $showAddTaskSheet)
        }
        .padding([.horizontal, .top])
        .padding(.bottom, 8)
        .gesture(listGesture)
    }
    
    /// Swipe up for the task list, swipe down to put it away.
    var listGesture: some Gesture {
        DragGesture(minimumDistance: 24)
            .onEnded { value in
                showTaskList = value.translation.height < 0
            }
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
