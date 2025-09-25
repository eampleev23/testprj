import UIKit

class ViewController: UIViewController {
    
    @IBOutlet weak var btnCancelLoadFile: UIButton!
    @IBOutlet weak var progressBar: UIProgressView!
    @IBOutlet weak var progressLabel: UILabel!
    @IBOutlet weak var speedLabel: UILabel!
    @IBOutlet weak var timeRemainingLabel: UILabel!
    
    // Переменные для управления загрузкой
    private var isDownloadCancelled = false
    private var downloadStartTime: Date?
    private var lastUpdateTime: Date?
    private var lastProgress: Float = 0.0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        startDownload()
    }
    
    private func setupUI() {
        progressBar.progress = 0.0
        progressLabel.text = "Прогресс: 0%"
        speedLabel.text = "Скорость: 0 KB/s"
        timeRemainingLabel.text = "Осталось: --:--"
        btnCancelLoadFile.isEnabled = false
    }
    
    @IBAction func onClick(_ sender: Any) {
        if !btnCancelLoadFile.isEnabled {
            // Начало загрузки
            startDownload()
        } else {
            // Отмена загрузки
            cancelDownload()
        }
    }
    
    private func startDownload() {
        setupUI()
        isDownloadCancelled = false
        downloadStartTime = Date()
        lastUpdateTime = Date()
        lastProgress = 0.0
        
        btnCancelLoadFile.setTitle("Отменить загрузку", for: .normal)
        btnCancelLoadFile.isEnabled = true
        
        downloadLargeFile { [weak self] in
            self?.downloadCompleted()
        }
    }
    
    private func cancelDownload() {
        isDownloadCancelled = true
        btnCancelLoadFile.setTitle("Загрузить файл", for: .normal)
        btnCancelLoadFile.isEnabled = false
        
        showCancellationAlert()
    }
    
    private func downloadLargeFile(completion: @escaping () -> Void) {
        DispatchQueue.global(qos: .background).async { [weak self] in
            let totalSteps = 4
            let fileSize: Int64 = 100 * 1024 * 1024 // 100 MB для расчета скорости
            
            for step in 1...totalSteps {
                // Проверяем отмену
                if self?.isDownloadCancelled == true {
                    print("Загрузка отменена на шаге \(step)")
                    return
                }
                
                // Имитация загрузки блока данных
                Thread.sleep(forTimeInterval: 1.0)
                
                let progress = Float(step) / Float(totalSteps)
                let downloadedBytes = Int64(progress * Float(fileSize))
                
                // Обновляем UI через централизованный метод
                self?.updateProgressUI(progress: progress, downloadedBytes: downloadedBytes, totalBytes: fileSize)
            }
            
            // Завершение загрузки
            if self?.isDownloadCancelled == false {
                DispatchQueue.main.async {
                    completion()
                }
            }
        }
    }
    
    // Централизованный метод обновления UI
    private func updateProgressUI(progress: Float, downloadedBytes: Int64, totalBytes: Int64) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            // Обновляем прогресс-бар
            self.progressBar.setProgress(progress, animated: true)
            
            // Обновляем процент выполнения
            self.progressLabel.text = String(format: "Прогресс: %d%%", Int(progress * 100))
            
            // Рассчитываем и обновляем скорость загрузки
            let speed = self.calculateDownloadSpeed(
                downloadedBytes: downloadedBytes,
                progress: progress
            )
            self.speedLabel.text = speed
            
            // Рассчитываем и обновляем оставшееся время
            let timeRemaining = self.calculateTimeRemaining(
                progress: progress,
                downloadedBytes: downloadedBytes
            )
            self.timeRemainingLabel.text = timeRemaining
            
            print("Прогресс: \(Int(progress * 100))%, Скорость: \(speed), Осталось: \(timeRemaining)")
        }
    }
    
    private func calculateDownloadSpeed(downloadedBytes: Int64, progress: Float) -> String {
        guard let startTime = downloadStartTime, progress > 0 else {
            return "Скорость: 0 KB/s"
        }
        
        let currentTime = Date()
        let timeElapsed = currentTime.timeIntervalSince(startTime)
        
        if timeElapsed > 0 {
            let bytesPerSecond = Double(downloadedBytes) / timeElapsed
            if bytesPerSecond < 1024 {
                return String(format: "Скорость: %.0f B/s", bytesPerSecond)
            } else if bytesPerSecond < 1024 * 1024 {
                return String(format: "Скорость: %.1f KB/s", bytesPerSecond / 1024)
            } else {
                return String(format: "Скорость: %.1f MB/s", bytesPerSecond / (1024 * 1024))
            }
        }
        
        return "Скорость: 0 KB/s"
    }
    
    private func calculateTimeRemaining(progress: Float, downloadedBytes: Int64) -> String {
        guard let startTime = downloadStartTime, progress > 0, progress < 1.0 else {
            return "Осталось: --:--"
        }
        
        let currentTime = Date()
        let timeElapsed = currentTime.timeIntervalSince(startTime)
        let totalTimeEstimated = timeElapsed / Double(progress)
        let timeRemaining = totalTimeEstimated - timeElapsed
        
        if timeRemaining > 0 {
            let minutes = Int(timeRemaining) / 60
            let seconds = Int(timeRemaining) % 60
            return String(format: "Осталось: %02d:%02d", minutes, seconds)
        }
        
        return "Осталось: --:--"
    }
    
    private func downloadCompleted() {
        btnCancelLoadFile.setTitle("Загрузить файл", for: .normal)
        btnCancelLoadFile.isEnabled = false
        
        // Финальное обновление UI
        progressBar.setProgress(1.0, animated: true)
        progressLabel.text = "Прогресс: 100%"
        speedLabel.text = "Скорость: Завершено"
        timeRemainingLabel.text = "Осталось: 00:00"
        
        showCompletionAlert()
    }
    
    private func showCompletionAlert() {
        let alert = UIAlertController(
            title: "Загрузка завершена",
            message: "Файл успешно загружен!",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func showCancellationAlert() {
        let alert = UIAlertController(
            title: "Загрузка отменена",
            message: "Загрузка файла была прервана",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
