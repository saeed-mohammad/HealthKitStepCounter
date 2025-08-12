//
//  ViewController.swift
//  HealthKitTest
//
//  Created by saeed shaikh on 12/08/25.
//

import UIKit
import HealthKit

class ViewController: UIViewController {

   @IBOutlet weak var label: UILabel!
   private let viewModel = HealthViewModel()
   
   override func viewDidLoad() {
      super.viewDidLoad()
      // Do any additional setup after loading the view.
      
      // Bind the ViewModel to update the UI
      viewModel.stepsToday = { [weak self] steps in
         self?.label.text = "Steps today: \(steps)"
      }
      
      // Request permission and load initial steps
     viewModel.requestPermission()
   }

   @IBAction func manualStepAction(_ sender: Any) {
      viewModel.addManualSteps(5.0)
   }
   

}

