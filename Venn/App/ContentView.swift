import SwiftUI

enum ExpandState: Equatable {
    case collapsed
    case partial
    case full
}

struct ContentView: View {
    @State private var router = Router()
    
    @State private var expansionState: ExpandState = .collapsed
    @State private var showAddTaskSheet: Bool = false
    
    @State private var tasks: [TaskItem] = .load()
    @State private var taskToComplete: TaskItem?
    
    var body: some View {
        VStack {
            diagram
            
            expandableTaskPanel
        }
        .ignoresSafeArea()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .gesture(stateGesture)
        .sensoryFeedback(.impact, trigger: expansionState)
        .animation(.smooth, value: expansionState)
        .onChange(of: tasks) {
            tasks.save()
        }
        .sheet(isPresented: $showAddTaskSheet) {
            AddTaskSheet(showAddTaskSheet: $showAddTaskSheet) { task in
                tasks.append(task)
            }
            .presentationDetents([.height(280)])
            .presentationCornerRadius(50)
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
        GeometryReader { geo in
            let size = geo.size
            
            VennDiagram(viewWidth: size.width, viewHeight: size.height, tasks: tasks) { task in
                taskToComplete = task
            }
        }
        .background(.blue.opacity(0.5))
        .clipShape(ContainerRelativeShape())
    }
    
    var expandableTaskPanel: some View {
        Group {
            if !(expansionState == .collapsed) {
                VStack {
                    if expansionState == .full {
                        AllTasksView(tasks: $tasks)
                    }
                    
                    if expansionState == .partial || expansionState == .full {
                        AddTaskButton(showAddTaskSheet: $showAddTaskSheet)
                    }
                }
            }
        }
        .padding([.horizontal, .bottom])
        .transition(.move(edge: .bottom))
    }
    
    var stateGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                print(value.translation.height)
            }
            .onEnded { value in
                switch expansionState {
                case .collapsed:
                    if value.translation.height < 0 {
                        expansionState = .partial
                    }
                case .partial:
                    if !tasks.isEmpty && value.translation.height < 0 {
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
    ContentView()
        .preferredColorScheme(.dark)
}
