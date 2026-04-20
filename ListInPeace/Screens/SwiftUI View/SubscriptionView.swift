//
//  SubscriptionView.swift
//  ListInPeace
//
//  Created by Yuvraj Singh on 02/04/26.
//

import SwiftUI

struct SubscriptionView: View {
    
    @Environment(\.dismiss) var dismiss
    @State private var selectedPlan: Plan = .yearly
    
    var body: some View {
       
        NavigationStack {
               
            ScrollView {
                VStack(spacing: 25) {
                    
                    //  Close Button
                    HStack {
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(.gray)
                            
                        }
                    }
                    
                    //  Header
                    VStack(spacing: 8) {
                        
                        Image(systemName: "crown.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.yellow)
                        
                        Text("Go Premium")
                            .font(.largeTitle.bold())
                        
                        Text("Unlock all features")
                            .foregroundColor(.gray)
                    }
                    
                    //  Features
                    VStack(alignment: .leading, spacing: 12) {
                        FeatureRow(text: "Unlimited Memo's")
                        FeatureRow(text: "No ads")
                        FeatureRow(text: "AI Suggestions")
                        FeatureRow(text: "Diary Journal")
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(16)
                    
                    Divider()
                    
                    // Plans
                    VStack(spacing: 12) {
                        PlanCard(
                            title: "Yearly",
                            price: "₹999 / year",
                            subtitle: "Best value",
                            isSelected: selectedPlan == .yearly
                        )
                        .onTapGesture { selectedPlan = .yearly }
                        
                        PlanCard(
                            title: "Monthly",
                            price: "₹199 / month",
                            subtitle: "Flexible",
                            isSelected: selectedPlan == .monthly
                        )
                        .onTapGesture { selectedPlan = .monthly }
                    }
                    
                    // Continue Button
                    Button {
                        print("Selected Plan:", selectedPlan)
                    } label: {
                        Text("Continue")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .foregroundColor(.white)
                            .background(
                                ZStack {
                                    // 🔵 glow layer
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(Color.blue.opacity(0.25))
                                        .blur(radius: 10)
                                    
                                    //  glass layer
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(.blue)
                                }
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.white.opacity(1.0), lineWidth: 1)
                            )
                            .cornerRadius(20)
                            .shadow(color: .blue.opacity(0.4), radius: 12, y: 6)
                    }
                    //  Footer
                    VStack(spacing: 6) {
                        Button("Restore Purchase") {
                            print("Restore tapped")
                        }
                        .foregroundColor(.blue)
                        
                        Text("Terms • Privacy")
                            .font(.footnote)
                            .foregroundColor(.gray)
                    }
                }
                .padding()
            }
            .navigationBarHidden(true)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

#Preview {
    SubscriptionView()
}

struct FeatureRow: View {
    let text: String
    
    var body: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
            Text(text)
        }
    }
}

struct PlanCard: View {
    let title: String
    let price: String
    let subtitle: String
    let isSelected: Bool
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text(price).bold()
        }
        .padding()
        .background(
            isSelected ? Color.blue.opacity(0.15) : Color(.secondarySystemBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isSelected ? Color.blue : Color.gray.opacity(0.2),
                        lineWidth: isSelected ? 2 : 1)
        )
        .cornerRadius(14)
        .shadow(color: isSelected ? Color.blue.opacity(0.3) : .clear, radius: 5)
    }
}

enum Plan {
    case monthly
    case yearly
}
