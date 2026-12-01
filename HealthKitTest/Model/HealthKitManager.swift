//
//  HealthKitManager.swift
//  HealthKitTest
//
//  Created by saeed shaikh on 12/08/25.
//

import Foundation
import HealthKit

enum HealthKitError: LocalizedError {
   case notAvailable
   case notAuthorized
   case underlying(Error)

   var errorDescription: String? {
      switch self {
      case .notAvailable:
         return "Health data is not available on this device."
      case .notAuthorized:
         return "Health access was not granted. Enable it in Settings > Health > Data Access."
      case .underlying(let error):
         return error.localizedDescription
      }
   }
}

class HealthKitManager {

   private let healthStore = HKHealthStore()
   private let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!

   func requestAuthorization(completion: @escaping (Result<Void, HealthKitError>) -> Void) {
      guard HKHealthStore.isHealthDataAvailable() else {
         completion(.failure(.notAvailable))
         return
      }

      healthStore.requestAuthorization(toShare: [stepType], read: [stepType]) { success, error in
         if let error = error {
            completion(.failure(.underlying(error)))
         } else {
            // `success` only means the prompt completed. Read access can't be
            // detected; write access is checked via authorizationStatus.
            completion(.success(()))
         }
      }
   }

   func getTodaySteps(completion: @escaping (Result<Double, HealthKitError>) -> Void) {
      let startOfDay = Calendar.current.startOfDay(for: Date())
      let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date())
      let query = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, error in
         if let error = error as? HKError, error.code == .errorNoData {
            // No samples today is a valid state, not a failure.
            completion(.success(0))
         } else if let error = error {
            completion(.failure(.underlying(error)))
         } else {
            completion(.success(result?.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0))
         }
      }
      healthStore.execute(query)
   }

   func addSteps(steps: Double, completion: @escaping (Result<Void, HealthKitError>) -> Void) {
      guard healthStore.authorizationStatus(for: stepType) == .sharingAuthorized else {
         completion(.failure(.notAuthorized))
         return
      }

      let quantity = HKQuantity(unit: HKUnit.count(), doubleValue: steps)
      let end = Date()
      // Record steps over a one-minute window instead of a zero-length sample.
      let start = end.addingTimeInterval(-60)
      let sample = HKQuantitySample(type: stepType, quantity: quantity, start: start, end: end)
      healthStore.save(sample) { success, error in
         if let error = error {
            completion(.failure(.underlying(error)))
         } else {
            completion(success ? .success(()) : .failure(.notAuthorized))
         }
      }
   }
}
