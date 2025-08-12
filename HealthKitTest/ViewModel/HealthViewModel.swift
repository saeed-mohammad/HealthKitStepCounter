//
//  HealthViewModel.swift
//  HealthKitTest
//
//  Created by saeed shaikh on 12/08/25.
//

import Foundation

class HealthViewModel {
   private let healthKitManager = HealthKitManager()
   
   var stepsToday:((Double)-> Void)?
   
   func requestPermission(){
      healthKitManager.requestAuthorization { success in
         if success {
            self.fetchTodaySteps()
         }
      }
   }
   
   func fetchTodaySteps(){
      healthKitManager.getTodaySteps { steps in
         DispatchQueue.main.async {
            self.stepsToday?(steps)
         }
      }
   }
   
   func addManualSteps(_ steps: Double) {
      healthKitManager.addSteps(steps: steps) { success in
         if success {
            self.fetchTodaySteps()
         }
      }
   }
}
