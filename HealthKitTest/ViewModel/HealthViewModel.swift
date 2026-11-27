//
//  HealthViewModel.swift
//  HealthKitTest
//
//  Created by saeed shaikh on 12/08/25.
//

import Foundation

class HealthViewModel {
   private let healthKitManager = HealthKitManager()

   /// Called on the main thread with today's step total.
   var stepsToday: ((Int) -> Void)?
   /// Called on the main thread with a user-facing error message.
   var onError: ((String) -> Void)?

   /// Becomes true once the Health permission prompt has been answered.
   private var permissionResolved = false

   func requestPermission() {
      healthKitManager.requestAuthorization { [weak self] result in
         switch result {
         case .success:
            self?.permissionResolved = true
            self?.fetchTodaySteps()
         case .failure(let error):
            self?.report(error)
         }
      }
   }

   /// Refresh for foreground events; does nothing until the permission prompt is resolved.
   func refreshIfReady() {
      guard permissionResolved else { return }
      fetchTodaySteps()
   }

   func fetchTodaySteps() {
      healthKitManager.getTodaySteps { [weak self] result in
         switch result {
         case .success(let steps):
            DispatchQueue.main.async { self?.stepsToday?(Int(steps)) }
         case .failure(let error):
            self?.report(error)
         }
      }
   }

   func addManualSteps(_ steps: Double) {
      healthKitManager.addSteps(steps: steps) { [weak self] result in
         switch result {
         case .success:
            self?.fetchTodaySteps()
         case .failure(let error):
            self?.report(error)
         }
      }
   }

   private func report(_ error: HealthKitError) {
      DispatchQueue.main.async { [weak self] in
         self?.onError?(error.localizedDescription)
      }
   }
}
