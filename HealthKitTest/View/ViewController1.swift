//
//  ViewController1.swift
//  HealthKitTest
//
//  Created by saeed shaikh on 12/08/25.
//

import UIKit
import HealthKit

class ViewController1: UIViewController {
   
   @IBOutlet weak var label: UILabel!
   let healthStore = HKHealthStore()

   
   override func viewDidLoad() {
      super.viewDidLoad()
      // Do any additional setup after loading the view.
      HelthPermission()
      getTodaySteps()
      
   }

   @IBAction func manualStepAction(_ sender: Any) {
      addSteps(steps: 5.0)
   }
   
   func HelthPermission(){
      if HKHealthStore.isHealthDataAvailable() {
         print("HealthKit framework support on this device")

         let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
         healthStore.requestAuthorization(toShare: [stepType], read: [stepType]) { success, error in
             print("Permission granted: \(success)")
         }
      }else{
         print("HealthKit framework not support on this device")
      }
   }

   func getTodaySteps() {
      let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
      let startOfDay = Calendar.current.startOfDay(for: Date())
      let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date())
      let query = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
         if let sum = result?.sumQuantity() {
            print("Steps today: \(sum.doubleValue(for: HKUnit.count()))")
            DispatchQueue.main.async {
               self.label.text = "Steps today: \(sum.doubleValue(for: HKUnit.count()))"
            }
         }
      }
      healthStore.execute(query)
   }

   func addSteps(steps: Double) {
       let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
       let quantity = HKQuantity(unit: HKUnit.count(), doubleValue: steps)
       let sample = HKQuantitySample(type: stepType, quantity: quantity, start: Date(), end: Date())
       healthStore.save(sample) { success, error in
           print("Saved: \(success)")

          if let error = error {
             print("Error saving steps: \(error.localizedDescription)")
             return
          }

          if success {
             DispatchQueue.main.async {
                self.getTodaySteps()
             }
          }
       }
   }
}
