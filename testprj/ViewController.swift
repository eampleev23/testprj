//
//  ViewController.swift
//  testprj
//
//  Created by Евгений Амплеев on 19.09.2025.
//

import UIKit

class ViewController: UIViewController {
    
    @IBOutlet weak var progressBar: UIProgressView!
    
    override func viewDidLoad() {
        
        super.viewDidLoad()
        
        // Задаем начальное значение прогресс бару
        progressBar.progress = 0.0
        
        // Тестовый вызов
        downloadLargeFile { [weak self] in
            self?.showCompletionAlert()
        }
    }
    
    private func downloadLargeFile(completion: @escaping () -> Void){
        // Запускаем задачу в фоновом потоке (global) + обозначаем приоритет через .background (используется для задач, о которых пользователь не знает и которые не требуют его действий) в qos
        
        // async говорит об асинхронном запуске
        DispatchQueue.global(qos: .background).async {
            
            // Имитация загрузки файла с прогрессом
            let totalSteps = 4  // (4 шага по 25%)
            
            for step in 1...totalSteps {
                
                // Имитация задержки загрузки
                Thread.sleep(forTimeInterval: 1.0)
                
                let progress = Float(step) / Float(totalSteps)
                
                DispatchQueue.main.async { [weak self] in
                    self?.progressBar.setProgress(progress, animated: true)
                    print("Прогресс: \(Int(progress * 100))%")
                }
            }
            
            // Загрузка завершена, вызываем completion
            DispatchQueue.main.async {
                completion()
            }
            
        }
    }
    
    private func showCompletionAlert(){
        
        let alert = UIAlertController(
            title: "Загрузка завершена",
            message: "Файл успешно загружен!",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "ОК", style: .default))
        present(alert, animated: true)
    }

}

