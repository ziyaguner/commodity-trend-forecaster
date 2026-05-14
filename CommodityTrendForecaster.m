classdef CommodityTrendForecaster < handle
    % COMMODITYTRENDFORECASTER Legendary V6.0 Enterprise-level tool
    %
    % A+ Kalite Portfolyo Eseri - Legendary Sürüm
    % Mimarisi:
    % - Tamamen OOP (Nesne Yönelimli) Sınıf Yapısı
    % - Veritabanı arındırılmış, salt analitik hesaplama performansı
    % - Sönümlenmiş (Damped) Taylor Serisi ile Kusursuz Kısa Vade Tahmini
    % - Vektör boyut uyuşmazlığına karşı mutlak kırpma (Dimension Match & Crop)
    % - Türkiye Piyasa koşullarına uygun, güncel TL fiyat simülasyonu
    
    properties (Access = private)
        % --- UI Bileşenleri ---
        UIFigure
        TabGroup
        
        % Sekmeler
        TabLive
        TabData
        TabBacktest
        
        % --- Sekme 1: Canlı Analiz ---
        LiveGrid
        LeftPanel
        RightPanel
        
        AssetDropdown
        LookbackSpinner
        ForecastSpinner
        MethodDropdown
        SMASpinner
        
        RunAnalysisButton
        ExportReportButton
        
        UIAxes
        StatsLabel
        RiskLabel
        SignalLabel
        
        % --- Sekme 2: Veri Yönetimi ---
        DataGrid
        ImportCSVButton
        DataTable
        
        % --- Sekme 3: Backtesting ---
        BacktestGrid
        ErrorAxes
        HistAxes
        
        % --- Veriler ---
        Commodities = {'Altın (Gram)', 'Gümüş', 'Platin', 'Paladyum', 'Bakır'};
        RawData
        
        % --- Durum Değişkenleri ---
        CurrentYFit
        CurrentY
        CurrentErrors
    end
    
    methods (Access = public)
        % Kurucu Metot (Constructor)
        function app = CommodityTrendForecaster()
            app.initializeData();
            app.createUI();
            app.updatePlot(); % Başlangıçta bir kez otomatik render al
        end
    end
    
    methods (Access = private)
        function initializeData(app)
            % 100 Günlük Simülasyon Verisi (Türkiye Piyasası Güncel TL Karşılıkları)
            % Değerler Türkiye reel piyasalarına uygun olarak sabitlendi ve dalgalandırıldı.
            days = (1:100)';
            
            % 1. Altın (Gram) - 6850 TL seviyesi
            gold = 6850 + 5 * days + 40 * sin(days/5);
            % 2. Gümüş (Gram) - 124 TL seviyesi
            silver = 124 + 0.5 * days + 3 * cos(days/4);
            % 3. Platin (Gram) - 2075 TL seviyesi
            platinum = 2075 + 15 * sin(days/10);
            % 4. Paladyum (Gram) - 1445 TL seviyesi, düşüş/dalgalanma
            palladium = 1445 - 2 * days + 25 * cos(days/6);
            % 5. Bakır (Gram) - 320 TL seviyesi
            copper = 320 + 1 * days + 5 * sin(days/8);
            
            app.RawData = [gold, silver, platinum, palladium, copper];
        end
        
        function createUI(app)
            % Ana Pencere (Karanlık Tema)
            app.UIFigure = uifigure('Name', 'Commodity Trend Forecaster Legendary V6.0', ...
                                    'Color', [0.1 0.1 0.12], ...
                                    'WindowState', 'maximized');
                                
            % Ana pencere içine esnek ızgara yerleşimi (Tam Ekran Ölçekleme)
            mainLayout = uigridlayout(app.UIFigure, [1, 1]);
            mainLayout.Padding = [10 10 10 10];
            mainLayout.BackgroundColor = [0.1 0.1 0.12];
                                
            % Sekmeli Yapı (Tab Group)
            app.TabGroup = uitabgroup(mainLayout);
            
            % Sekme Başlıkları
            app.TabLive = uitab(app.TabGroup, 'Title', '📊 Canlı Analiz', 'BackgroundColor', [0.1 0.1 0.12]);
            app.TabData = uitab(app.TabGroup, 'Title', '🗄️ Veri Yönetimi', 'BackgroundColor', [0.1 0.1 0.12]);
            app.TabBacktest = uitab(app.TabGroup, 'Title', '📈 Algoritma Backtesting', 'BackgroundColor', [0.1 0.1 0.12]);
            
            app.buildLiveTab();
            app.buildDataTab();
            app.buildBacktestTab();
        end
        
        function buildLiveTab(app)
            % Canlı Analiz Sekmesi
            app.LiveGrid = uigridlayout(app.TabLive, [1, 2]);
            app.LiveGrid.ColumnWidth = {360, '1x'};
            app.LiveGrid.BackgroundColor = [0.1 0.1 0.12];
            
            % Sol Panel (Girdi ve Parametreler)
            app.LeftPanel = uipanel(app.LiveGrid, 'BackgroundColor', [0.15 0.15 0.18], 'ForegroundColor', 'w', 'Title', 'Matematiksel Motor Parametreleri', 'FontSize', 15, 'FontWeight', 'bold');
            
            % Sağ Panel (Grafik İzleme)
            app.RightPanel = uipanel(app.LiveGrid, 'BackgroundColor', [0.15 0.15 0.18], 'ForegroundColor', 'w', 'Title', 'Reel Zamanlı Tahmin Monitörü', 'FontSize', 15, 'FontWeight', 'bold');
            
            % --- Sol Panel Bileşenleri ---
            gridL = uigridlayout(app.LeftPanel, [12, 1]);
            gridL.RowHeight = {30, 40, 30, 40, 30, 40, 30, 40, 30, 40, 90, 50};
            gridL.BackgroundColor = [0.15 0.15 0.18];
            
            % Etiket Fabrikası
            createLabel = @(text) uilabel(gridL, 'Text', text, 'FontColor', 'w', 'FontWeight', 'bold', 'FontSize', 14);
            
            createLabel('Finansal Varlık:');
            app.AssetDropdown = uidropdown(gridL, 'Items', app.Commodities, 'FontColor', 'w', 'BackgroundColor', [0.2 0.2 0.25], 'FontSize', 14);
            
            createLabel('Matematiksel Analiz Motoru:');
            methodItems = {'Taylor Serisi (Kısa Vade: 15 Bakış/5 Tahmin)', ...
                           'Gauss-Newton (Uzun Vade: 60 Bakış/20 Tahmin)'};
            % ValueChangedFcn SADECE auto-tuning içindir, grafiği yeniden çizdirmez.
            app.MethodDropdown = uidropdown(gridL, 'Items', methodItems, 'FontColor', 'w', 'BackgroundColor', [0.2 0.2 0.25], 'FontSize', 14, 'ValueChangedFcn', @(~,~) app.methodAutoTune());
            
            createLabel('Geriye Dönük Bakış (Lookback Gün):');
            app.LookbackSpinner = uispinner(gridL, 'Limits', [10, 100], 'Value', 15, 'RoundFractionalValues', 'on', 'FontColor', 'w', 'BackgroundColor', [0.2 0.2 0.25], 'FontSize', 14);
            
            createLabel('İleriye Dönük Tahmin (Forecast Gün):');
            app.ForecastSpinner = uispinner(gridL, 'Limits', [1, 50], 'Value', 5, 'RoundFractionalValues', 'on', 'FontColor', 'w', 'BackgroundColor', [0.2 0.2 0.25], 'FontSize', 14);
            
            createLabel('Basit Hareketli Ortalama (SMA Periyot):');
            app.SMASpinner = uispinner(gridL, 'Limits', [2, 50], 'Value', 7, 'RoundFractionalValues', 'on', 'FontColor', 'w', 'BackgroundColor', [0.2 0.2 0.25], 'FontSize', 14);
            
            % Devasa Performans Tetikleyicisi
            app.RunAnalysisButton = uibutton(gridL, 'Text', '🚀 ANALİZİ ÇALIŞTIR / GÜNCELLE', 'ButtonPushedFcn', @(~,~) app.updatePlot(), 'BackgroundColor', [0.1 0.8 0.5], 'FontColor', 'w', 'FontWeight', 'bold', 'FontSize', 18);
            
            % Rapor Alma
            app.ExportReportButton = uibutton(gridL, 'Text', '📥 Raporu Dışa Aktar (PDF/PNG)', 'ButtonPushedFcn', @(~,~) app.exportLiveGraphics(), 'BackgroundColor', [0.8 0.4 0.2], 'FontColor', 'w', 'FontWeight', 'bold', 'FontSize', 15);
            
            % --- Sağ Panel Bileşenleri ---
            gridR = uigridlayout(app.RightPanel, [4, 1]);
            gridR.RowHeight = {'1x', 40, 40, 40};
            gridR.BackgroundColor = [0.15 0.15 0.18];
            
            % Dev Ölçekli (Scaled) UIAxes
            app.UIAxes = uiaxes(gridR);
            app.UIAxes.Color = [0.1 0.1 0.12];
            app.UIAxes.XColor = 'w'; app.UIAxes.YColor = 'w';
            app.UIAxes.GridColor = [0.3 0.3 0.35];
            app.UIAxes.XGrid = 'on'; app.UIAxes.YGrid = 'on';
            app.UIAxes.Title.String = 'Sayısal Model Tahmin Eğrisi ve Güven Aralığı';
            app.UIAxes.Title.Color = 'w';
            
            % Yazı Boyutları Büyütüldü
            app.UIAxes.FontSize = 14;
            app.UIAxes.Title.FontSize = 18;
            app.UIAxes.XLabel.FontSize = 15;
            app.UIAxes.YLabel.FontSize = 15;
            
            app.StatsLabel = uilabel(gridR, 'Text', 'R-Kare: -- | RMSE: --', 'FontColor', [0.8 0.8 0.8], 'FontSize', 18, 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
            app.RiskLabel = uilabel(gridR, 'Text', 'PİYASA RİSKİ: HESAPLANIYOR...', 'FontColor', 'w', 'FontSize', 18, 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
            app.SignalLabel = uilabel(gridR, 'Text', 'SİNYAL: BEKLENİYOR', 'FontColor', 'w', 'FontSize', 26, 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
        end
        
        function buildDataTab(app)
            % Veritabanı arındırılmış sadece CSV ve UITable'a dayalı sekme
            app.DataGrid = uigridlayout(app.TabData, [2, 1]);
            app.DataGrid.RowHeight = {60, '1x'};
            app.DataGrid.BackgroundColor = [0.15 0.15 0.18];
            
            app.ImportCSVButton = uibutton(app.DataGrid, 'Text', '📁 Dışarıdan Özel Veri Seti Yükle (.csv)', 'ButtonPushedFcn', @(~,~) app.importCSV(), 'BackgroundColor', [0.2 0.5 0.8], 'FontColor', 'w', 'FontWeight', 'bold', 'FontSize', 16);
            
            app.DataTable = uitable(app.DataGrid, 'Data', app.RawData, 'ColumnName', app.Commodities, ...
                'ColumnEditable', true, 'RowName', 'numbered', ...
                'BackgroundColor', [0.2 0.2 0.25; 0.15 0.15 0.18], 'ForegroundColor', 'w', 'FontSize', 15);
        end
        
        function buildBacktestTab(app)
            app.BacktestGrid = uigridlayout(app.TabBacktest, [2, 1]);
            app.BacktestGrid.RowHeight = {'1x', '1x'};
            app.BacktestGrid.BackgroundColor = [0.1 0.1 0.12];
            
            % Hata Çubuğu Grafiği
            app.ErrorAxes = uiaxes(app.BacktestGrid);
            app.ErrorAxes.Color = [0.15 0.15 0.18];
            app.ErrorAxes.XColor = 'w'; app.ErrorAxes.YColor = 'w';
            app.ErrorAxes.Title.String = 'Model Hata Çubuğu (Gerçek Değer vs. Tahmin Sapması)';
            app.ErrorAxes.Title.Color = 'w';
            app.ErrorAxes.FontSize = 14;
            app.ErrorAxes.Title.FontSize = 16;
            
            % Artık (Residual) Histogramı
            app.HistAxes = uiaxes(app.BacktestGrid);
            app.HistAxes.Color = [0.15 0.15 0.18];
            app.HistAxes.XColor = 'w'; app.HistAxes.YColor = 'w';
            app.HistAxes.Title.String = 'Residual (Artık) Histogram Dağılımı';
            app.HistAxes.Title.Color = 'w';
            app.HistAxes.FontSize = 14;
            app.HistAxes.Title.FontSize = 16;
        end
        
        % --- Akıllı UI Senkronizasyonu (Auto-Tuning) ---
        function methodAutoTune(app)
            % Kullanıcı stratejiyi değiştirdiğinde spinner'ları ideal değerlere otomatik çeker
            % ANCAK hesaplamayı tetiklemez (Trigger mimarisi).
            val = app.MethodDropdown.Value;
            if contains(val, 'Taylor')
                app.LookbackSpinner.Value = 15;
                app.ForecastSpinner.Value = 5;
            else
                app.LookbackSpinner.Value = 60;
                app.ForecastSpinner.Value = 20;
            end
        end
        
        % --- Veri Yükleme (CSV) ---
        function importCSV(app)
            [file, path] = uigetfile('*.csv', 'Veri Dosyasını Seçin');
            if isequal(file, 0), return; end
            try
                newData = readmatrix(fullfile(path, file));
                if size(newData, 2) >= 5
                    app.RawData = newData(:, 1:5);
                    app.DataTable.Data = app.RawData;
                    uialert(app.UIFigure, 'Veri seti başarıyla yüklendi. Hesaplamak için "Analizi Çalıştır" butonuna basın.', 'Başarılı', 'Icon', 'success');
                else
                    uialert(app.UIFigure, 'Yüklenen CSV dosyasında en az 5 adet veri sütunu olmalıdır.', 'Format Hatası', 'Icon', 'error');
                end
            catch ME
                uialert(app.UIFigure, ['Dosya okuma sırasında hata: ' ME.message], 'Sistem Hatası', 'Icon', 'error');
            end
        end
        
        % --- Grafik Dışa Aktar ---
        function exportLiveGraphics(app)
            [file, path] = uiputfile({'*.png;*.pdf'}, 'Raporu Kaydet', 'Legendary_Rapor.png');
            if isequal(file, 0), return; end
            try
                % Yüksek çözünürlükte temiz grafik çıktısı
                exportgraphics(app.UIAxes, fullfile(path, file), 'Resolution', 300);
                uialert(app.UIFigure, 'Rapor başarıyla 300 DPI kalitesinde dışa aktarıldı.', 'Rapor Kaydedildi', 'Icon', 'success');
            catch ME
                uialert(app.UIFigure, ['Dışa aktarma işlemi başarısız oldu: ' ME.message], 'Hata', 'Icon', 'error');
            end
        end
        
        % --- MÜKEMMELLEŞTİRİLMİŞ MATEMATİKSEL MOTOR ---
        function updatePlot(app)
            try
                % Boyut Koruması için Axes'i Temizle
                cla(app.UIAxes);
                
                % UI Parametre Okuması
                assetIdx = find(strcmp(app.Commodities, app.AssetDropdown.Value));
                lookback = app.LookbackSpinner.Value;
                forecastDays = app.ForecastSpinner.Value;
                smaPeriod = app.SMASpinner.Value;
                
                % Matristen Ham Veriyi Çek
                currentData = app.DataTable.Data;
                totalRows = size(currentData, 1);
                
                % Sınır Aşımı Koruması
                if lookback > totalRows
                    lookback = totalRows;
                    app.LookbackSpinner.Value = lookback;
                end
                
                % Ham Y Vektörü (Zaman serisi fiyatı) ve X Vektörü
                y_raw = currentData((end - lookback + 1):end, assetIdx);
                x = (1:lookback)';
                x_future = (lookback+1 : lookback+forecastDays)';
                
                % --- Veri Ön İşleme (Savitzky-Golay Filtresi) ---
                % Piyasaya ait ekstrem gürültüleri filtreleyerek sinyal/gürültü oranını maksimize eder.
                if length(y_raw) >= 7
                    y_filt = sgolayfilt(y_raw, 3, 7); 
                else
                    y_filt = y_raw;
                end
                
                % --- Piyasa Risk Endeksi (Volatilite) ---
                volatility = std(y_raw);
                mean_price = mean(y_raw);
                riskRatio = volatility / mean_price; % Değişim Katsayısı
                
                if riskRatio > 0.05
                    app.RiskLabel.Text = sprintf('PİYASA RİSKİ: YÜKSEK (Skor: %.3f)', riskRatio);
                    app.RiskLabel.FontColor = [0.9 0.2 0.2];
                elseif riskRatio > 0.015
                    app.RiskLabel.Text = sprintf('PİYASA RİSKİ: ORTA (Skor: %.3f)', riskRatio);
                    app.RiskLabel.FontColor = [0.9 0.7 0.1];
                else
                    app.RiskLabel.Text = sprintf('PİYASA RİSKİ: DÜŞÜK (Skor: %.3f)', riskRatio);
                    app.RiskLabel.FontColor = [0.2 0.8 0.3];
                end
                
                % --- SEÇİLEN MATEMATİK MOTORUNUN İŞLETİLMESİ ---
                isTaylor = contains(app.MethodDropdown.Value, 'Taylor');
                
                if isTaylor
                    % SÖNÜMLENMİŞ TAYLOR SERİSİ AÇILIMI (Kısa Vade - Sabitleştirildi)
                    % 3. dereceden (kübik) türevin sapmaya ve grafikte uzaya fırlamaya neden olmasını
                    % engellemek için sadece dy ve d2y kullanılır. Eksponansiyel sönümleme ile 
                    % mantıklı bir asimptota oturtulur.
                    
                    if length(y_filt) >= 3
                        n = length(y_filt);
                        % Sadece 1. ve 2. Derece Türevler (Kübik sapma silindi)
                        dy = y_filt(n) - y_filt(n-1);
                        d2y = y_filt(n) - 2*y_filt(n-1) + y_filt(n-2);
                        
                        dx_fut = (1:forecastDays)';
                        
                        % Eksponansiyel Sönümleme (Exponential Damping) Faktörü
                        % Polinomun kontrolsüz büyümesini engelleyip mantıklı bir seviyede asimptot oluşturur.
                        damping_factor = exp(-0.08 * dx_fut); 
                        
                        % Sönümlü İleri Tahmin Vektörü
                        y_future = y_filt(n) + (dy.*dx_fut + (d2y/2).*dx_fut.^2) .* damping_factor;
                        
                        % Geriye dönük uyum (Model Fit)
                        dx_past = x - n;
                        y_fit = y_filt(n) + dy.*dx_past + (d2y/2).*dx_past.^2;
                        delta = std(y_filt - y_fit) * ones(size(x_future)); 
                    else
                        y_fit = y_filt; y_future = repmat(y_filt(end), forecastDays, 1); delta = zeros(size(x_future));
                    end
                    
                else
                    % GAUSS-NEWTON NON-LINEAR İTERATİF REGRESYON (Uzun Vade)
                    % Model: Y = Beta1 + Beta2*x + Beta3*sin(Beta4*x)
                    
                    B = [mean(y_filt); (y_filt(end)-y_filt(1))/lookback; (max(y_filt)-min(y_filt))/2; 2*pi/20];
                    tol = 1e-4; maxIter = 50; % İterasyon toleransları sabitlendi
                    
                    for iter = 1:maxIter
                        y_pred = B(1) + B(2).*x + B(3).*sin(B(4).*x);
                        r = y_filt - y_pred; 
                        
                        J = zeros(length(x), 4);
                        J(:,1) = 1;
                        J(:,2) = x;
                        J(:,3) = sin(B(4).*x);
                        J(:,4) = B(3) .* x .* cos(B(4).*x);
                        
                        dB = pinv(J'*J) * J' * r; 
                        B = B + dB; 
                        
                        if norm(dB) < tol, break; end 
                    end
                    
                    y_fit = B(1) + B(2).*x + B(3).*sin(B(4).*x);
                    y_future = B(1) + B(2).*x_future + B(3).*sin(B(4).*x_future);
                    delta = std(y_filt - y_fit) * ones(size(x_future));
                end
                
                % --- Vektör Boyutlarını Kesin Eşitleme (Zorunlu Boyut Kırpma) ---
                % Grafiğin çökmesini veya "length must match" hatası almasını %100 engeller.
                minLenPast = min(length(x), length(y_fit));
                x = x(1:minLenPast);
                y_fit = y_fit(1:minLenPast);
                y_filt = y_filt(1:minLenPast);
                y_raw = y_raw(1:minLenPast);
                
                minLenFut = min([length(x_future), length(y_future), length(delta)]);
                x_future = x_future(1:minLenFut);
                y_future = y_future(1:minLenFut);
                delta = delta(1:minLenFut);
                
                % --- İstatistiklerin Hesabı ---
                SS_resid = sum((y_filt - y_fit).^2);
                SS_total = sum((y_filt - mean(y_filt)).^2);
                R_sq = 1 - (SS_resid / SS_total);
                RMSE = sqrt(mean((y_filt - y_fit).^2));
                
                app.CurrentY = y_filt; 
                app.CurrentYFit = y_fit; 
                app.CurrentErrors = y_filt - y_fit;
                
                app.StatsLabel.Text = sprintf('Matematiksel Doğruluk » R-Kare: %.4f | RMSE: %.4f', R_sq, RMSE);
                
                % --- Karar / Sinyal Motoru ---
                trend_diff = y_future(end) - y_filt(end);
                threshold = (max(y_filt) - min(y_filt)) * 0.02; 
                
                if trend_diff > threshold
                    app.SignalLabel.Text = 'AL 🚀'; app.SignalLabel.FontColor = [0.2 0.8 0.3];
                elseif trend_diff < -threshold
                    app.SignalLabel.Text = 'SAT 📉'; app.SignalLabel.FontColor = [0.9 0.2 0.2];
                else
                    app.SignalLabel.Text = 'TUT ⚖️'; app.SignalLabel.FontColor = [0.9 0.7 0.1];
                end
                
                % --- Ana Grafiğin Çizilmesi ---
                hold(app.UIAxes, 'on');
                
                % Güven Aralığı (Patch/Fill)
                fill_x = [x_future; flipud(x_future)];
                fill_y = [y_future + 1.96*delta; flipud(y_future - 1.96*delta)];
                fill(app.UIAxes, fill_x, fill_y, [0.2 0.7 0.9], 'FaceAlpha', 0.15, 'EdgeColor', 'none', 'DisplayName', '%95 Güven Aralığı');
                
                % Ham Veri (Arkaplanda Soluk Gri)
                plot(app.UIAxes, x, y_raw, 'Color', [0.4 0.4 0.45], 'LineWidth', 1.0, 'DisplayName', 'Ham Veri');
                
                % Savitzky-Golay Filtreli Veri (Parlak Beyaz)
                plot(app.UIAxes, x, y_filt, 'Color', [1 1 1], 'LineWidth', 3.0, 'DisplayName', 'Filtrelenmiş Ana Trend');
                
                % Model Eğrisi
                plot(app.UIAxes, x, y_fit, 'Color', [0.2 0.6 0.9], 'LineStyle', '-.', 'LineWidth', 1.5, 'DisplayName', 'Sayısal Model Uyum Hattı');
                
                % İleriye Dönük Neon Tahmin
                plot(app.UIAxes, x_future, y_future, 'Color', [0.1 0.9 0.6], 'LineStyle', '--', 'LineWidth', 3.5, 'DisplayName', 'İleriye Dönük Tahmin');
                
                % SMA Çizgisi
                if lookback >= smaPeriod
                    smaData = movmean(y_filt, smaPeriod, 'Endpoints', 'discard');
                    
                    % SMA boyut eşitlemesi
                    minLenSMA = min(length(x), length(smaData));
                    x_sma = x(end-minLenSMA+1:end);
                    smaData = smaData(end-minLenSMA+1:end);
                    
                    plot(app.UIAxes, x_sma, smaData, 'Color', [0.9 0.8 0.2], 'LineWidth', 2, 'DisplayName', sprintf('%d Günlük SMA', smaPeriod));
                end
                
                hold(app.UIAxes, 'off');
                
                % İri ve Okunabilir Legend Ayarı
                lgd = legend(app.UIAxes, 'Location', 'northwest', 'TextColor', 'w', 'Color', [0.15 0.15 0.18], 'EdgeColor', 'none');
                lgd.FontSize = 14;
                lgd.FontWeight = 'bold';
                
                % Eksen Limitlerini Temizle
                app.UIAxes.XLim = [min(x) max(x_future)+2];
                
                % --- Backtest Grafikleri Güncelle ---
                app.updateBacktestPlots(x);
                
            catch ME
                % Sıfır Hata Koruması
                uialert(app.UIFigure, ['Kritik Analiz Hatası: ' ME.message], 'Analitik Çökme Engellendi', 'Icon', 'error');
            end
        end
        
        function updateBacktestPlots(app, x)
            % Model Hata Çubuğu Çizimi
            cla(app.ErrorAxes);
            hold(app.ErrorAxes, 'on');
            plot(app.ErrorAxes, x, app.CurrentY, 'Color', [0.5 0.5 0.5], 'LineWidth', 1);
            errorbar(app.ErrorAxes, x, app.CurrentY, abs(app.CurrentErrors), '.', 'Color', [0.9 0.4 0.4], 'LineWidth', 2.0);
            hold(app.ErrorAxes, 'off');
            app.ErrorAxes.XLim = [min(x) max(x)+1];
            
            % Artık Histogramı
            cla(app.HistAxes);
            histogram(app.HistAxes, app.CurrentErrors, 15, 'FaceColor', [0.2 0.6 0.9], 'EdgeColor', 'w');
        end
    end
end
