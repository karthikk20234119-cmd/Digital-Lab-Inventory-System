# Comprehensive Digital Lab Inventory System with QR/Barcode Integration

A production-ready, full-stack inventory management system for college departments with QR/Barcode scanning, role-based access control, and comprehensive tracking features.

## 🚀 Features

- **Multi-Department Management**: Support for CSE, EEE, MECH, CIVIL departments
- **QR/Barcode Integration**: Scan and generate QR codes for assets
- **Asset Lifecycle Tracking**: Track assets from procurement to disposal
- **Issue/Return Management**: Complete workflow for asset borrowing
- **Smart Notifications**: Alerts for expiry, low stock, maintenance, overdue returns
- **Role-Based Access Control**: Admin, Dept Head, Lab Manager, Technician, Student, Auditor
- **Multi-Factor Authentication**: Enhanced security with 2FA
- **Real-time Dashboards**: Analytics and insights
- **Export Options**: CSV, PDF, XLSX export for reports
- **PWA Support**: Mobile-friendly progressive web app
- **Cloud-Ready**: AWS/GCP deployment configuration included
- **Complete Audit Trails**: Track all system activities

## 📁 Project Structure

```
digital-lab-inventory-system/
├── backend/          # Node.js/Express API server
├── frontend/         # React.js PWA application
├── docs/             # Documentation and diagrams
└── README.md         # This file
```

## 🛠 Technology Stack

### Frontend
- React.js 18+
- Material-UI (MUI)
- React Router v6
- Axios
- Chart.js
- react-qr-reader / QuaggaJS
- PWA support

### Backend
- Node.js 18+
- Express.js
- PostgreSQL
- Sequelize ORM
- JWT Authentication
- Nodemailer (Email notifications)
- Multer (File uploads)
- QRcode library

### Infrastructure
- PostgreSQL Database
- AWS EC2 / GCP Compute
- AWS RDS / Cloud SQL
- AWS S3 / Cloud Storage
- Nginx (Reverse proxy)
- Docker & Docker Compose

## 📋 Prerequisites

- Node.js 18+ and npm
- PostgreSQL 14+
- Git
- Docker (optional, for containerized deployment)

## 🔧 Installation

### 1. Clone the Repository

```bash
git clone <repository-url>
cd digital-lab-inventory-system
```

### 2. Quick Setup (Recommended)

**For Windows PowerShell:**
```powershell
.\setup.ps1
```

**For Linux/Mac Bash:**
```bash
chmod +x setup.sh
./setup.sh
```

**Manual Setup:**

### 3. Backend Setup

**Windows PowerShell:**
```powershell
cd backend
npm install
```

**Linux/Mac Bash:**
```bash
cd backend && npm install
```

Create a `.env` file in the `backend` directory:

```env
# Server
PORT=5000
NODE_ENV=development

# Database
DB_HOST=localhost
DB_PORT=5432
DB_NAME=lab_inventory_db
DB_USER=postgres
DB_PASSWORD=your_password

# JWT
JWT_SECRET=your_jwt_secret_key_min_32_chars
JWT_REFRESH_SECRET=your_refresh_secret_key_min_32_chars
JWT_EXPIRE=24h
JWT_REFRESH_EXPIRE=7d

# Email (SendGrid)
SENDGRID_API_KEY=your_sendgrid_api_key
EMAIL_FROM=noreply@labinventory.com

# SMS (Twilio - Optional)
TWILIO_ACCOUNT_SID=your_twilio_sid
TWILIO_AUTH_TOKEN=your_twilio_token
TWILIO_PHONE_NUMBER=your_twilio_phone

# AWS S3 (Optional)
AWS_ACCESS_KEY_ID=your_aws_key
AWS_SECRET_ACCESS_KEY=your_aws_secret
AWS_REGION=us-east-1
AWS_S3_BUCKET=lab-inventory-uploads

# Frontend URL
FRONTEND_URL=http://localhost:3000

# QR Code
QR_CODE_SECRET=your_qr_encryption_secret
```

### 3. Database Setup

```bash
# Create database
createdb lab_inventory_db

# Or using PostgreSQL CLI
psql -U postgres
CREATE DATABASE lab_inventory_db;
\q

# Run migrations
cd backend
npm run migrate

# Seed initial data (optional)
npm run seed
```

### 4. Frontend Setup

**Windows PowerShell:**
```powershell
cd frontend
npm install
```

**Linux/Mac Bash:**
```bash
cd frontend && npm install
```

Create a `.env` file in the `frontend` directory:

```env
REACT_APP_API_URL=http://localhost:5000/api
REACT_APP_ENABLE_PWA=true
```

### 5. Run Development Servers

**Backend:**

Windows PowerShell:
```powershell
cd backend
npm run dev
```

Linux/Mac Bash:
```bash
cd backend && npm run dev
```

Server runs on `http://localhost:5000`

**Frontend:**

Windows PowerShell (in a new terminal):
```powershell
cd frontend
npm start
```

Linux/Mac Bash (in a new terminal):
```bash
cd frontend && npm start
```

App runs on `http://localhost:3000`

## 🔐 Default Admin Credentials

After seeding the database:
- **Email**: admin@labinventory.com
- **Password**: Admin@123
- **Role**: Admin

**⚠️ Important**: Change these credentials in production!

## 📚 API Documentation

### Authentication Endpoints

- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - User login
- `POST /api/auth/2fa/enable` - Enable 2FA
- `POST /api/auth/2fa/verify` - Verify 2FA code
- `POST /api/auth/refresh` - Refresh JWT token
- `POST /api/auth/logout` - Logout

### Asset Endpoints

- `GET /api/assets` - Get all assets
- `POST /api/assets` - Create asset
- `GET /api/assets/:id` - Get asset by ID
- `PUT /api/assets/:id` - Update asset
- `DELETE /api/assets/:id` - Delete asset
- `POST /api/assets/scan` - Scan QR/Barcode

### Transaction Endpoints

- `POST /api/transactions/issue` - Issue asset
- `POST /api/transactions/return` - Return asset
- `GET /api/transactions` - Get all transactions
- `GET /api/transactions/:id` - Get transaction by ID

### Department Endpoints

- `GET /api/departments` - Get all departments
- `POST /api/departments` - Create department
- `PUT /api/departments/:id` - Update department

### Report Endpoints

- `GET /api/reports/spending` - Spending by department
- `GET /api/reports/utilization` - Asset utilization
- `GET /api/reports/borrowing` - Borrowing patterns
- `GET /api/reports/export` - Export reports (CSV/PDF/XLSX)

Full API documentation available in `backend/README.md`

## 🎯 User Roles

| Role | Permissions |
|------|------------|
| **Admin** | Full system access, user management, all CRUD operations |
| **Department Head** | Department-wide access, approve high-value transactions |
| **Lab Manager** | Manage lab assets, issue/return, maintenance scheduling |
| **Technician** | Asset maintenance, repair logs, inventory updates |
| **Student** | View available assets, request issue, return assets |
| **Auditor** | Read-only access, generate reports, view audit logs |

## 🔄 Asset Lifecycle

1. **Procurement** → Asset added to system
2. **QR Generation** → QR code created and attached
3. **Active Use** → Asset available for issue
4. **Issue** → Asset borrowed by user
5. **Return** → Asset returned and available again
6. **Maintenance** → Scheduled or emergency repairs
7. **Disposal** → Asset marked for disposal/retirement

## 📱 Mobile Features

- PWA support for offline access
- QR code scanning via device camera
- Responsive design for all screen sizes
- Push notifications (when deployed with service worker)

## 🚢 Deployment

### Docker Deployment

```bash
# Build and run with Docker Compose
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```

### AWS Deployment

See `docs/DEPLOYMENT.md` for detailed AWS deployment instructions.

## 🧪 Testing

```bash
# Backend tests
cd backend
npm test

# Frontend tests
cd frontend
npm test
```

## 📊 Diagrams

System diagrams available in `docs/`:
- System Architecture Diagram
- Flowchart
- ER Diagram
- UML Use Case Diagram
- UML Sequence Diagram
- UML Activity Diagram

## 🔒 Security Considerations

- JWT tokens with refresh mechanism
- Password hashing with bcrypt
- Input validation and sanitization
- SQL injection prevention (ORM)
- XSS protection
- CORS configuration
- Rate limiting
- HTTPS in production
- Environment variable protection

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License.

## 👥 Authors

- Full-Stack Development Team

## 🙏 Acknowledgments

- Material-UI for the component library
- React team for the excellent framework
- PostgreSQL community

## 📞 Support

For issues and questions, please open an issue on GitHub.

---

**Note**: This is a comprehensive production-ready system. Ensure all environment variables are properly configured before deployment.

