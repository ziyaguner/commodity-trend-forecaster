<div align="center">

# 📈 Commodity Trend Forecaster (Legendary V6.0)

<p align="center">
  <b>A+ Kalite Portfolyo Eseri | Enterprise-Level MATLAB Tool</b><br/>
  Finansal varlıkların (Altın, Gümüş, Platin vb.) kısa ve uzun vadeli trendlerini öngörmek için geliştirilmiş, 
  tamamen nesne yönelimli (OOP) ve yüksek performanslı analitik tahmin motoru.
</p>

[![MATLAB](https://img.shields.io/badge/MATLAB-R2023a+-0076A8?style=for-the-badge&logo=mathworks&logoColor=white)](https://mathworks.com/products/matlab.html)
[![License: MIT](https://img.shields.io/badge/License-MIT-F59E0B?style=for-the-badge&logo=opensourceinitiative&logoColor=white)](LICENSE)

<br/>

### 📸 Gerçek Uygulama Ekran Görüntüleri

<p align="center">
  <img src="./ss1.png" alt="Canlı Analiz - Altın" width="48%" style="border-radius: 8px; border: 1px solid #333;" />
  &nbsp;
  <img src="./ss3.png" alt="Canlı Analiz - Gümüş" width="48%" style="border-radius: 8px; border: 1px solid #333;" />
</p>
<p align="center">
  <img src="./ss2.png" alt="Backtest Paneli" width="60%" style="border-radius: 8px; border: 1px solid #333;" />
</p>

</div>

---

## 🌌 Proje Hakkında

**Commodity Trend Forecaster (Legendary V6.0)**, MATLAB platformu üzerinde salt matematiksel analitik performansı hedefleyerek sıfırdan inşa edilmiş, veritabanından bağımsız ve modüler bir tahmin uygulamasıdır. Proje, Türkiye piyasa koşullarına uygun, güncel TL bazlı fiyat dalgalanmalarını simüle eder ve *Taylor Serisi* ile *Gauss-Newton* iteratif regresyon modellerini kullanarak fiyat tahminleri üretir.

---

## ✨ Öne Çıkan Özellikler

* **🧬 Matematiksel Çift Motor (Dual Engine):**
  * **Sönümlenmiş (Damped) Taylor Serisi:** Kısa vadeli tahminler (15 gün bakış, 5 gün ileri) için ekstrem sapmaları ve kübik patlamaları önleyen özel eksponansiyel sönümleme algoritması.
  * **Gauss-Newton İteratif Regresyon:** Uzun vadeli tahminler (60 gün bakış, 20 gün ileri) için lineer olmayan (non-linear) periyodik dalga formasyonlarını algılayan gelişmiş regresyon.
* **🛡️ Vektör Boyut Koruması:** Matrix/vektör uyuşmazlıklarına karşı geliştirilen *Dimension Match & Crop* algoritmasıyla sıfır çökmeli pürüzsüz çalışma grafiği.
* **📊 Veri İşleme & Gürültü Temizleme:** Piyasaya ait ekstrem gürültüleri filtrelemek için entegre *Savitzky-Golay Filtresi*.
* **⚖️ Dinamik Risk Endeksi & Karar Motoru:** Değişim katsayısına göre volatiliteyi analiz edip; **AL 🚀, SAT 📉, TUT ⚖️** sinyalleri üreten algoritmik karar mekanizması.
* **UI/UX Tasarımı:** Karanlık tema (Dark Mode), tam ekran esnek Grid yapısı ve interaktif Dashboard'u ile profesyonel kurumsal görünüm.

---

## 🛠️ Teknolojik Altyapı ve Mimarisi

* **Dil:** `MATLAB` (Classdef OOP)
* **Arayüz (GUI):** `uifigure`, `uigridlayout`, `uitabgroup`
* **Matematiksel Fonksiyonlar:** `pinv()` (Pseudo-inverse), `std()`, `sgolayfilt()`, `movmean()`
* **Mimarî Yaklaşım:** Uygulama tamamen tek bir sınıf (`classdef`) üzerinden sarmalanmış olup global değişkenlerden arındırılmış temiz kod (Clean Code) prensiplerine uyar.

---

## 🚀 Hızlı Kurulum ve Çalıştırma

Projeyi kendi bilgisayarınızda (MATLAB R2023a ve üzeri tavsiye edilir) çalıştırmak için:

1. **Repoyu bilgisayarınıza klonlayın:**
   ```bash
   git clone https://github.com/ziyaguner/commodity-trend-forecaster.git
   ```

2. **MATLAB üzerinden dizini açın:**
   İndirdiğiniz klasörü MATLAB'da çalışma dizini (Current Folder) olarak ayarlayın.

3. **Uygulamayı başlatın:**
   Komut penceresine (Command Window) aşağıdaki komutu girin:
   ```matlab
   app = CommodityTrendForecaster();
   ```

---

## 🤝 Katkıda Bulunma

Finansal modellemeler, algoritmik trading metotları veya UI iyileştirmeleri hakkında fikirleriniz varsa bir "Pull Request" (PR) oluşturmaktan çekinmeyin!

<div align="center">
  <i>"Veri yalan söylemez, modeller sapabilir. Biz sapmaları düzeltiriz."</i>
</div>
