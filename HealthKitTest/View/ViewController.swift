//
//  ViewController.swift
//  HealthKitTest
//
//  Created by saeed shaikh on 12/08/25.
//

import UIKit

class ViewController: UIViewController {

   @IBOutlet weak var label: UILabel!
   private let viewModel = HealthViewModel()

   override func viewDidLoad() {
      super.viewDidLoad()

      label.text = "Loading…"

      // Bind the ViewModel to update the UI
      viewModel.stepsToday = { [weak self] steps in
         self?.label.text = "Steps today: \(steps)"
      }
      viewModel.onError = { [weak self] message in
         self?.showError(message)
      }

      // Refresh whenever the app returns to the foreground
      NotificationCenter.default.addObserver(self,
                                             selector: #selector(refreshSteps),
                                             name: UIApplication.didBecomeActiveNotification,
                                             object: nil)

      // Request permission and load initial steps
      viewModel.requestPermission()
   }

   @objc private func refreshSteps() {
      viewModel.refreshIfReady()
   }

   @IBAction func manualStepAction(_ sender: Any) {
      viewModel.addManualSteps(5.0)
   }

   private func showError(_ message: String) {
      if label.text == "Loading…" {
         label.text = "Steps today: –"
      }
      guard presentedViewController == nil else { return }
      let alert = UIAlertController(title: "HealthKit", message: message, preferredStyle: .alert)
      alert.addAction(UIAlertAction(title: "OK", style: .default))
      present(alert, animated: true)
   }
}
