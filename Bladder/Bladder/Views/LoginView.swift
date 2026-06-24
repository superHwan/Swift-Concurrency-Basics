//
//  LoginView.swift
//  Bladder
//
//  Created by Sanny on 2026/5/19.
//
import SwiftUI

struct LoginView: View {
    @AppStorage("username") var username = ""
    @State private var isDisplayingChat: Bool = false
    @EnvironmentObject var vm: BladderViewModel
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                Text("Bladder")
                    .font(.system(size: 40).bold())
                    .fontDesign(.monospaced)
                    .foregroundStyle(Color("LightPink"))
                
                
                HStack {
                    TextField("Enter username", text: $username)
                        .textFieldStyle(.roundedBorder)
                    //                    .keyboardType(.default)
                    
                    Spacer()
                    
                    Button {
                        vm.userName = username
                        isDisplayingChat.toggle()
                        username = ""
                    } label: {
                        Image(systemName: "arrowshape.right.circle.fill")
                            .foregroundStyle(username.isEmpty ? .gray : .lightPink)
                    }
                    .disabled(username.isEmpty)
                }
                .font(.title)
                .padding(10)
            }
            .navigationDestination(isPresented: $isDisplayingChat) {
                ChatView()
            }
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(BladderViewModel())
}
