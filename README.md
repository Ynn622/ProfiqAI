# 📈 投資智聊 AI - 個股評級系統

<p align="center">
  <img src="https://img.shields.io/badge/Vue-3.5%2B-4FC08D?logo=vue.js&logoColor=white" alt="Vue">
  <img src="https://img.shields.io/badge/Python-3.9%2B-3776AB?logo=python&logoColor=white" alt="Python Backend">
  <img src="https://img.shields.io/badge/OpenAI-GPT--4o%20%26%205-FF6A00?logo=openai&logoColor=white" alt="OpenAI GPT">
  <img src="https://img.shields.io/badge/ECharts-5.5%2B-AA344D?logo=apache-echarts&logoColor=white" alt="ECharts">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Finvestchat.net%2Fversion.json&query=%24.version&label=Latest Version&color=9ecbff" alt="Version">
</p>
<p align="center">
  <strong>📈 個股全面向健檢，快速搜出好股！</strong>
</p>

「投資智聊 AI」是一個基於人工智慧技術的台股分析平台，提供全方位的投資決策支援工具。透過整合技術面、籌碼面、消息面與基本面的四大分析維度，搭配 AI 智能助理，幫助投資人快速了解股票表現，做出更明智的投資決策。

## ✨ 主要功能

### 🔍 智能股票搜尋
- **快速查詢**：支援股票代碼與公司名稱搜尋
- **台股全覆蓋**：涵蓋台股市場眾多上市上櫃股票
- **搜尋記錄**：自動保存搜尋歷史，方便快速存取

### 📊 股票速覽儀表板
- **即時股價**：顯示即時股價、漲跌幅、成交量等關鍵資訊
- **互動式 K 線圖**：採用 ECharts 提供專業級的股價走勢圖表
- **隔日漲跌預測**：基於 AI 模型分析的隔日上漲機率預測
- **四大面向評分**：一目了然的多維度評估卡片

### 📈 四大維度深度分析儀表

#### 🔧 技術面分析
- 多種技術指標計算與評估（MA、MACD、RSI、KD 等）
- 技術型態辨識

#### 🧮 籌碼面分析  
- 三大法人進出統計與視覺化
- 主力籌碼集中度觀察
- 融資融券變化追蹤
- 大戶持股比例分析

#### 📰 消息面分析
- 相關新聞即時整理
- AI 新聞情緒分數評估
- 關鍵事件標注

#### 💰 基本面分析
- 財務指標深度評估
- 營收獲利趨勢分析
- EPS、ROE、本益比等關鍵數據
- 視覺化呈現個股歷年同月表現

### ☁️ 新聞股雲功能
- **相關性分析**：找出走勢相關性高的個股
- **文字雲視覺化**：以詞雲呈現相關性強度

### 🤖 AI 智聊機器人
- **24/7 投資諮詢**：全天候線上投資問答服務
- **多模型支援**：支援 GPT-4o、GPT-5 等多種 AI 模型
- **會話管理**：完整的對話歷史記錄與管理功能
- **個股深度分析**：針對特定股票提供客製化分析建議
- **投資知識問答**：回答各類投資理財相關問題

### 👤 個人化功能
- **會員系統**：透過 Supabase 提供安全的身份驗證
- **自選股清單**：建立與管理個人化觀察清單


## 📁 專案結構

```text
ProfiqAI/
├── frontend/        # Vue 網站
├── backend/         # FastAPI 服務
├── supabase/        # 資料庫結構
├── .github/         # 部署流程
└── start.command    # 本機一鍵啟動
```

```
frontend/
├── public/             # 靜態資源
│   ├── icons/          # 圖示檔案
│   └── CNAME           # GitHub Pages 自訂網域
├── src/
│   ├── assets/         # 樣式資源
│   ├── components/     # Vue 組件
│   │   ├── AnalysisView/    # 分析頁面組件
│   │   ├── Button/          # 按鈕組件
│   │   ├── Common/          # 共用組件
│   │   └── SummaryView/     # 速覽頁面組件
│   ├── data/           # 靜態資料
│   ├── router/         # 路由設定
│   ├── services/       # API 服務
│   ├── utils/          # 工具函數
│   │   ├── apiConfig.js     # API 設定
│   │   ├── authService.js   # 身份驗證服務
│   │   ├── authStore.js     # 身份驗證狀態
│   │   ├── supabase.js      # Supabase 客戶端
│   │   └── ...
│   ├── views/          # 頁面視圖
│   ├── App.vue         # 根組件
│   └── main.js         # 應用入口
├── index.html          # HTML 模板
├── vite.config.js      # Vite 設定
└── package.json        # 專案設定
```

## 🎯 適用對象

- **個人投資者**：想要快速了解股票多面向資訊
- **投資新手**：需要全方位分析工具協助學習投資知識
- **經驗投資者**：希望透過 AI 技術輔助投資決策
- **技術分析愛好者**：喜歡透過圖表與指標進行分析
- **價值投資者**：注重基本面與財務數據分析

## 🌟 使用特色

### 🎨 現代化介面設計
- 清晰簡潔的視覺設計語言
- 響應式佈局，完美適配桌面與行動裝置
- 流暢的動畫與過渡效果
- 直覺式的操作體驗

### 🔮 AI 驅動的智能分析
- 深度學習預測模型
- 自然語言處理技術
- 智能化資料處理與分析
- 個性化投資建議生成

### 📊 專業級視覺化
- ECharts 驅動的互動式圖表
- K 線圖、柱狀圖、折線圖等多種圖表類型
- 詞雲、熱力圖等進階視覺化

### 📱 跨平台支援
- 響應式設計適應各種螢幕尺寸
- 無需下載安裝，瀏覽器即開即用

## 🚀 快速開始

### 本機開發

在 `ProfiqAI` 倉庫根目錄執行 `./start.command`，或在 macOS 雙擊該檔。前端使用 `http://localhost:5173`，後端使用 `http://127.0.0.1:7860`。終端機內可用 Ctrl+R 重啟前後端，或用 Ctrl+C 關閉。

前後端的環境變數分別依照 `frontend/.env.example` 與 `backend/.env.example` 設定。Supabase 的聊天資料表結構位於 `supabase/chat_schema.sql`。

### 部署

兩個 workflow 都可在 GitHub Actions 手動執行。推送到 `main` 時，只會觸發有變更的服務。

- `deploy-frontend.yml` 從 `frontend/` 建置並發布到 GitHub Pages。Pages 的來源設為 GitHub Actions，並在倉庫設定 `VITE_SUPABASE_URL` 和 `VITE_SUPABASE_ANON_KEY`。
- `deploy-backend.yml` 打包 `backend/` 發布到既有的 Hugging Face Space。請在同一個 GitHub 倉庫設定 `HF_TOKEN` 和 `HF_SPACE_ID`。

### 線上使用
1. **開啟網站**：訪問 [投資智聊 AI](https://investchat.net)
2. **註冊/登入**：建立帳號或使用訪客模式
3. **搜尋股票**：在首頁搜尋框輸入股票代碼或公司名稱
4. **瀏覽分析**：查看股票速覽與四大面向的詳細分析
5. **使用 AI**：點擊右下角「智聊 AI」按鈕開始對話

## ⚠️ 風險提醒

**投資有風險，入市需謹慎**

- 本平台提供的所有資訊僅供參考，不構成投資建議
- AI 預測結果具有不確定性，實際投資請謹慎評估
- 股市投資存在虧損風險，請根據自身風險承受能力進行投資
- 建議搭配其他資訊來源，進行全面性的投資決策

## 📩 聯絡資訊
如有使用問題或建議，歡迎透過以下方式聯繫：
- GitHub Issues：提交問題回報或功能建議

---
<p align="center">
<strong>© 2025 InvestChat. 讓 AI 成為您的投資夥伴！</strong>
</p>
