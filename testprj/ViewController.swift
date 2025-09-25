//
//  ViewController.swift
//  testprj
//
//  Created by Евгений Амплеев on 19.09.2025.
//

import UIKit

class ViewController: UIViewController {
    
    
    // Создали прогресс вью
    @IBOutlet weak var progressBar: UIProgressView!
    
    override func viewDidLoad() {
        
        super.viewDidLoad()
        
        // Задаем начальное значение прогресс бару (1)
        progressBar.progress = 0.0
        
        // Тестовый вызов (вызываем функцию downloadLargeFile и сразу передаем ей функцию замыкание, которая по сути просто вызывает приватный метод текущего класса если такой есть с названием showCompletionAlert) (2)
        downloadLargeFile { [weak self] in
            self?.showCompletionAlert()
        }
    }
    
    // Вызывается downloadLargeFile с переданным замыканием с ключевым словом @escaping, говорящим о том что замыкание будет жить дольше, чем сам метод, в котором оно вызвано (3)
    private func downloadLargeFile(completion: @escaping () -> Void){
        
        // Запускаем асинхронно в фоновом потоке с приоритетом .background (4)
        DispatchQueue.global(qos: .background).async {
            
            // Заводим константу с количеством шагов
            let totalSteps = 4  // (4 шага по 25%)
            
            // запускаем цикл с количеством итераций равным количеству запланированных шагов
            for step in 1...totalSteps {
                
                // Имитируем 1 секундную задержку
                Thread.sleep(forTimeInterval: 1.0)
                
                // Получаем прогресс в процентах
                let progress = Float(step) / Float(totalSteps)
                
                // Обновляем значение в интерфейсе
                DispatchQueue.main.async { [weak self] in
                    self?.progressBar.setProgress(progress, animated: true)
                    
                    // Печатаем также в консоль прогресс в процентах
                    print("Прогресс: \(Int(progress * 100))%")
                }
            }
            
            // Загрузка завершена, запускаем переданное замыкание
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

