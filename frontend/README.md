# Lab Inventory System - Frontend

React.js Progressive Web Application for the Digital Lab Inventory System.

## 🚀 Quick Start

### Prerequisites

- Node.js 18+
- npm 9+

### Installation

```bash
# Install dependencies
npm install

# Copy environment file
cp .env.example .env

# Edit .env with your API URL
REACT_APP_API_URL=http://localhost:5000/api
```

### Run Development Server

```bash
npm start
```

App runs on `http://localhost:3000`

### Build for Production

```bash
npm run build
```

The build folder contains the production-ready app.

## 📱 Features

- **Responsive Design**: Works on desktop, tablet, and mobile
- **PWA Support**: Can be installed as a mobile app
- **QR Code Scanning**: Camera-based asset scanning
- **Real-time Notifications**: Push notifications for important events
- **Material-UI**: Beautiful, modern interface
- **Protected Routes**: Role-based access control

## 🎨 Pages

- **Login**: User authentication with 2FA support
- **Dashboard**: Overview of assets, statistics, and charts
- **Assets**: Browse, search, and manage assets
- **QR Scanner**: Scan QR codes using device camera
- **QR Generator**: Generate and download QR codes
- **Issue/Return**: Manage asset transactions
- **Reports**: Generate and export reports (PDF, CSV, XLSX)
- **Notifications**: View and manage notifications
- **Profile**: User profile and settings
- **Admin Panel**: Administrative controls (Admin only)

## 🔧 Environment Variables

- `REACT_APP_API_URL`: Backend API URL (default: http://localhost:5000/api)
- `REACT_APP_ENABLE_PWA`: Enable PWA features (default: true)

## 📝 License

MIT

