//
//  HealthKitManager.swift
//  HealthKitTest
//
//  Created by saeed shaikh on 12/08/25.
//

import Foundation
import HealthKit

class HealthKitManager {
   
   let healthStore = HKHealthStore()
   
   func requestAuthorization(completion: @escaping(Bool)->Void){
      guard HKHealthStore.isHealthDataAvailable() else {
         print("HealthKit not available on this device")
         completion(false)
         return
      }
      
      let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
      healthStore.requestAuthorization(toShare: [stepType], read: [stepType]) { success, error in
         if let error = error {
            print("Authorization error: \(error.localizedDescription)")
         }
         completion(success)
      }
   }
   
   func getTodaySteps(completion: @escaping (Double) -> Void) {
      let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
      let startOfDay = Calendar.current.startOfDay(for: Date())
      let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date())
      let query = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
         
         let steps = result?.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0
         completion(steps)
      }
      healthStore.execute(query)
   }
   
   func addSteps(steps: Double,completion: @escaping (Bool) -> Void) {
      let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
      let quantity = HKQuantity(unit: HKUnit.count(), doubleValue: steps)
      let sample = HKQuantitySample(type: stepType, quantity: quantity, start: Date(), end: Date())
      healthStore.save(sample) { success, error in
          print("Saved: \(success)")
         
         if let error = error {
            print("Error saving steps: \(error.localizedDescription)")
            return
         }
         
         completion(success)
      }
   }
   
}
