classdef CommodityTrendForecaster < handle
    % COMMODITYTRENDFORECASTER Sadeleştirilmiş Trend Analizi
    
    properties (Access = private)
        % --- UI Bileşenleri ---
        UIFigure
        MainGrid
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
        
        % --- Veriler ---
        Commodities = {'Altın (Gram)', 'Gümüş', 'Platin', 'Paladyum', 'Bakır'};
        RawData
    end
    
    methods (Access = public)
        function app = CommodityTrendForecaster()
            app.initializeData();
            app.createUI();
            app.updatePlot(); 
        end
    end
    
    methods (Access = private)
        function initializeData(app)
            % 100 Günlük Simülasyon Verisi (Türkiye Piyasası Güncel TL Karşılıkları)
            days = (1:100)';
            
            % Daha organik dalgalanmalar eklendi, saçma grafikleri azaltmak için gürültü düşürüldü
            gold = 6850 + 5 * days + 20 * sin(days/5) + randn(100,1)*5;
            silver = 124 + 0.5 * days + 1.5 * cos(days/4) + randn(100,1)*0.2;
            platinum = 2075 + 10 * sin(days/10) + randn(100,1)*3;
            palladium = 1445 - 2 * days + 15 * cos(days/6) + randn(100,1)*4;
            copper = 320 + 1 * days + 2 * sin(days/8) + randn(100,1)*1;
            
            app.RawData = [gold, silver, platinum, palladium, copper];
        end
        
        function createUI(app)
            % Ana Pencere (Karanlık Tema)
            app.UIFigure = uifigure('Name', 'Commodity Trend Forecaster', ...
                                    'Color', [0.1 0.1 0.12]);
            try app.UIFigure.WindowState = 'maximized'; catch; end
                                
            % Ana pencere içine esnek ızgara yerleşimi
            app.MainGrid = uigridlayout(app.UIFigure, [1, 2]);
            app.MainGrid.ColumnWidth = {360, '1x'};
            app.MainGrid.Padding = [10 10 10 10];
            app.MainGrid.BackgroundColor = [0.1 0.1 0.12];
            
            app.buildLivePanel();
        end
        
        function buildLivePanel(app)
            app.LeftPanel = uipanel(app.MainGrid, 'BackgroundColor', [0.15 0.15 0.18], 'ForegroundColor', 'w', 'Title', 'Parametreler', 'FontSize', 15, 'FontWeight', 'bold');
            app.RightPanel = uipanel(app.MainGrid, 'BackgroundColor', [0.15 0.15 0.18], 'ForegroundColor', 'w', 'Title', 'Tahmin Monitörü', 'FontSize', 15, 'FontWeight', 'bold');
            
            gridL = uigridlayout(app.LeftPanel, [12, 1]);
            gridL.RowHeight = {30, 40, 30, 40, 30, 40, 30, 40, 30, 40, 90, 50};
            gridL.BackgroundColor = [0.15 0.15 0.18];
            
            createLabel = @(text) uilabel(gridL, 'Text', text, 'FontColor', 'w', 'FontWeight', 'bold', 'FontSize', 14);
            
            createLabel('Finansal Varlık:');
            app.AssetDropdown = uidropdown(gridL, 'Items', app.Commodities, 'FontColor', 'w', 'BackgroundColor', [0.2 0.2 0.25], 'FontSize', 14);
            
            createLabel('Tahmin Modeli:');
            methodItems = {'Taylor Serisi (Kısa Vade)', ...
                           'Gauss-Newton (Uzun Vade)'};
            app.MethodDropdown = uidropdown(gridL, 'Items', methodItems, 'FontColor', 'w', 'BackgroundColor', [0.2 0.2 0.25], 'FontSize', 14, 'ValueChangedFcn', @(~,~) app.methodAutoTune());
            
            createLabel('Geriye Dönük Bakış (Gün):');
            app.LookbackSpinner = uispinner(gridL, 'Limits', [10, 100], 'Value', 15, 'RoundFractionalValues', 'on', 'FontColor', 'w', 'BackgroundColor', [0.2 0.2 0.25], 'FontSize', 14);
            
            createLabel('İleriye Dönük Tahmin (Gün):');
            app.ForecastSpinner = uispinner(gridL, 'Limits', [1, 50], 'Value', 5, 'RoundFractionalValues', 'on', 'FontColor', 'w', 'BackgroundColor', [0.2 0.2 0.25], 'FontSize', 14);
            
            createLabel('Hareketli Ortalama (SMA):');
            app.SMASpinner = uispinner(gridL, 'Limits', [2, 50], 'Value', 7, 'RoundFractionalValues', 'on', 'FontColor', 'w', 'BackgroundColor', [0.2 0.2 0.25], 'FontSize', 14);
            
            app.RunAnalysisButton = uibutton(gridL, 'Text', '🚀 ANALİZİ ÇALIŞTIR', 'ButtonPushedFcn', @(~,~) app.updatePlot(), 'BackgroundColor', [0.1 0.8 0.5], 'FontColor', 'w', 'FontWeight', 'bold', 'FontSize', 18);
            
            app.ExportReportButton = uibutton(gridL, 'Text', '📥 Raporu Dışa Aktar', 'ButtonPushedFcn', @(~,~) app.exportLiveGraphics(), 'BackgroundColor', [0.8 0.4 0.2], 'FontColor', 'w', 'FontWeight', 'bold', 'FontSize', 15);
            
            gridR = uigridlayout(app.RightPanel, [4, 1]);
            gridR.RowHeight = {'1x', 40, 40, 40};
            gridR.BackgroundColor = [0.15 0.15 0.18];
            
            app.UIAxes = uiaxes(gridR);
            app.UIAxes.Color = [0.1 0.1 0.12];
            app.UIAxes.XColor = 'w'; app.UIAxes.YColor = 'w';
            app.UIAxes.GridColor = [0.3 0.3 0.35];
            app.UIAxes.XGrid = 'on'; app.UIAxes.YGrid = 'on';
            app.UIAxes.Title.String = 'Fiyat ve Tahmin Grafiği';
            app.UIAxes.Title.Color = 'w';
            app.UIAxes.FontSize = 14;
            app.UIAxes.Title.FontSize = 18;
            app.UIAxes.XLabel.FontSize = 15;
            app.UIAxes.YLabel.FontSize = 15;
            
            app.StatsLabel = uilabel(gridR, 'Text', 'R-Kare: -- | RMSE: --', 'FontColor', [0.8 0.8 0.8], 'FontSize', 18, 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
            app.RiskLabel = uilabel(gridR, 'Text', 'PİYASA RİSKİ: HESAPLANIYOR...', 'FontColor', 'w', 'FontSize', 18, 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
            app.SignalLabel = uilabel(gridR, 'Text', 'SİNYAL: BEKLENİYOR', 'FontColor', 'w', 'FontSize', 26, 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
        end
        
        function methodAutoTune(app)
            val = app.MethodDropdown.Value;
            if contains(val, 'Taylor')
                app.LookbackSpinner.Value = 15;
                app.ForecastSpinner.Value = 5;
            else
                app.LookbackSpinner.Value = 60;
                app.ForecastSpinner.Value = 20;
            end
        end
        
        function exportLiveGraphics(app)
            [file, path] = uiputfile({'*.png;*.pdf'}, 'Raporu Kaydet', 'Analiz_Raporu.png');
            if isequal(file, 0), return; end
            try
                exportgraphics(app.UIAxes, fullfile(path, file), 'Resolution', 300);
                uialert(app.UIFigure, 'Rapor başarıyla kaydedildi.', 'Başarılı', 'Icon', 'success');
            catch ME
                uialert(app.UIFigure, ['Kayıt hatası: ' ME.message], 'Hata', 'Icon', 'error');
            end
        end
        
        function updatePlot(app)
            try
                cla(app.UIAxes);
                
                assetIdx = find(strcmp(app.Commodities, app.AssetDropdown.Value));
                lookback = app.LookbackSpinner.Value;
                forecastDays = app.ForecastSpinner.Value;
                smaPeriod = app.SMASpinner.Value;
                
                currentData = app.RawData;
                totalRows = size(currentData, 1);
                
                if lookback > totalRows
                    lookback = totalRows;
                    app.LookbackSpinner.Value = lookback;
                end
                
                y_raw = currentData((end - lookback + 1):end, assetIdx);
                x = (1:lookback)';
                x_future = (lookback+1 : lookback+forecastDays)';
                
                % SG Filtresi: lookback küçükse hatayı önle
                if length(y_raw) >= 7
                    y_filt = sgolayfilt(y_raw, 3, 7); 
                else
                    y_filt = y_raw;
                end
                
                % Piyasa Risk Endeksi
                volatility = std(y_raw);
                mean_price = mean(y_raw);
                riskRatio = volatility / (mean_price + eps);
                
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
                
                isTaylor = contains(app.MethodDropdown.Value, 'Taylor');
                n = length(y_filt);
                
                if isTaylor
                    % --- ROLLING (KAYAN) TAYLOR SERİSİ ---
                    if n >= 3
                        dy = y_filt(n) - y_filt(n-1);
                        d2y = y_filt(n) - 2*y_filt(n-1) + y_filt(n-2);
                        dx_fut = (1:forecastDays)';
                        
                        % Gelecek Tahmini (Sönümlenmiş)
                        damping_factor = exp(-0.08 * dx_fut); 
                        y_future = y_filt(n) + (dy.*dx_fut + (d2y/2).*dx_fut.^2) .* damping_factor;
                        
                        % R2 ve RMSE için y_fit
                        y_fit = zeros(n, 1);
                        y_fit(1:2) = y_filt(1:2);
                        for k = 3:n
                            dy_past = y_filt(k-1) - y_filt(k-2);
                            if k > 3
                                d2y_past = y_filt(k-1) - 2*y_filt(k-2) + y_filt(k-3);
                            else
                                d2y_past = 0;
                            end
                            y_fit(k) = y_filt(k-1) + dy_past + d2y_past/2;
                        end
                    else
                        y_fit = y_filt; y_future = repmat(y_filt(end), forecastDays, 1); 
                    end
                    
                else
                    % --- LEVENBERG-MARQUARDT DESTEKLİ GAUSS-NEWTON ---
                    B = [mean(y_filt); (y_filt(end)-y_filt(1))/(lookback+eps); (max(y_filt)-min(y_filt))/2; 2*pi/20];
                    tol = 1e-4; maxIter = 50; 
                    
                    for iter = 1:maxIter
                        y_pred = B(1) + B(2).*x + B(3).*sin(B(4).*x);
                        r = y_filt - y_pred; 
                        
                        J = zeros(length(x), 4);
                        J(:,1) = 1; J(:,2) = x; J(:,3) = sin(B(4).*x); J(:,4) = B(3) .* x .* cos(B(4).*x);
                        
                        % Ridge Tipi Regülarizasyon
                        H = J'*J + 0.01*eye(4);
                        dB = H \ (J' * r); 
                        
                        B = B + 0.5 * dB; 
                        if norm(dB) < tol, break; end 
                    end
                    
                    y_fit = B(1) + B(2).*x + B(3).*sin(B(4).*x);
                    y_future = B(1) + B(2).*x_future + B(3).*sin(B(4).*x_future);
                end
                
                % İstatistikler
                SS_resid = sum((y_filt - y_fit).^2);
                SS_total = sum((y_filt - mean(y_filt)).^2) + eps;
                R_sq = max(0, 1 - (SS_resid / SS_total));
                RMSE = sqrt(mean((y_filt - y_fit).^2));
                
                app.StatsLabel.Text = sprintf('Doğruluk » R-Kare: %.4f | RMSE: %.4f', R_sq, RMSE);
                
                % Karar / Sinyal Motoru
                trend_diff = y_future(end) - y_filt(end);
                threshold = (max(y_filt) - min(y_filt)) * 0.02; 
                
                if trend_diff > threshold
                    app.SignalLabel.Text = 'AL 🚀'; app.SignalLabel.FontColor = [0.2 0.8 0.3];
                elseif trend_diff < -threshold
                    app.SignalLabel.Text = 'SAT 📉'; app.SignalLabel.FontColor = [0.9 0.2 0.2];
                else
                    app.SignalLabel.Text = 'TUT ⚖️'; app.SignalLabel.FontColor = [0.9 0.7 0.1];
                end
                
                % Grafik Çizimleri
                hold(app.UIAxes, 'on');
                
                % Ham Veri (Gerçek Fiyat)
                plot(app.UIAxes, x, y_raw, 'Color', [1 1 1], 'LineWidth', 2.0, 'DisplayName', 'Gerçek Fiyat');
                
                % İleriye Dönük Tahmin
                plot(app.UIAxes, x_future, y_future, 'Color', [0.1 0.9 0.6], 'LineStyle', '--', 'LineWidth', 3.5, 'DisplayName', 'Tahmin');
                
                % Basit Hareketli Ortalama (SMA)
                if lookback >= smaPeriod
                    smaData = movmean(y_raw, [smaPeriod-1, 0]); 
                    plot(app.UIAxes, x, smaData, 'Color', [0.9 0.8 0.2], 'LineWidth', 2, 'DisplayName', sprintf('%d Günlük SMA', smaPeriod));
                end
                
                hold(app.UIAxes, 'off');
                
                lgd = legend(app.UIAxes, 'Location', 'northwest', 'TextColor', 'w', 'Color', [0.15 0.15 0.18], 'EdgeColor', 'none');
                lgd.FontSize = 14; lgd.FontWeight = 'bold';
                app.UIAxes.XLim = [min(x) max(x_future)+2];
                
            catch ME
                uialert(app.UIFigure, ['Analiz Hatası: ' ME.message], 'Hata', 'Icon', 'error');
            end
        end
    end
end