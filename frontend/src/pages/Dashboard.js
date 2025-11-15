import React, { useEffect, useState } from 'react';
import {
  Box,
  Grid,
  Paper,
  Typography,
  Card,
  CardContent,
  CircularProgress,
} from '@mui/material';
import {
  Inventory as InventoryIcon,
  SwapHoriz as SwapHorizIcon,
  Build as BuildIcon,
  Warning as WarningIcon,
} from '@mui/icons-material';
import { Chart as ChartJS, ArcElement, Tooltip, Legend, CategoryScale, LinearScale, BarElement } from 'chart.js';
import { Doughnut, Bar } from 'react-chartjs-2';
import { assetsAPI, transactionsAPI, notificationsAPI } from '../api/api';

ChartJS.register(ArcElement, Tooltip, Legend, CategoryScale, LinearScale, BarElement);

const Dashboard = () => {
  const [stats, setStats] = useState({
    totalAssets: 0,
    availableAssets: 0,
    issuedAssets: 0,
    overdueAssets: 0,
    pendingTransactions: 0,
  });
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchDashboardData();
  }, []);

  const fetchDashboardData = async () => {
    try {
      setLoading(true);
      
      // Fetch assets
      const assetsRes = await assetsAPI.getAll({ limit: 1 });
      const totalAssets = assetsRes.data.pagination?.total || 0;
      
      const availableRes = await assetsAPI.getAll({ status: 'Available', limit: 1 });
      const availableAssets = availableRes.data.pagination?.total || 0;
      
      const issuedRes = await assetsAPI.getAll({ status: 'Issued', limit: 1 });
      const issuedAssets = issuedRes.data.pagination?.total || 0;

      // Fetch transactions
      const transactionsRes = await transactionsAPI.getAll({ status: 'Active', limit: 1 });
      const pendingTransactions = transactionsRes.data.pagination?.total || 0;
      
      // Fetch overdue (would need to filter on client side or add endpoint)
      const overdueAssets = 0; // Placeholder

      setStats({
        totalAssets,
        availableAssets,
        issuedAssets,
        overdueAssets,
        pendingTransactions,
      });
    } catch (error) {
      console.error('Failed to fetch dashboard data:', error);
    } finally {
      setLoading(false);
    }
  };

  if (loading) {
    return (
      <Box display="flex" justifyContent="center" alignItems="center" minHeight="400px">
        <CircularProgress />
      </Box>
    );
  }

  const statusData = {
    labels: ['Available', 'Issued', 'Maintenance'],
    datasets: [
      {
        data: [stats.availableAssets, stats.issuedAssets, 0],
        backgroundColor: ['#4caf50', '#ff9800', '#f44336'],
      },
    ],
  };

  const StatCard = ({ title, value, icon, color }) => (
    <Card>
      <CardContent>
        <Box display="flex" justifyContent="space-between" alignItems="center">
          <Box>
            <Typography color="textSecondary" gutterBottom variant="body2">
              {title}
            </Typography>
            <Typography variant="h4">{value}</Typography>
          </Box>
          <Box sx={{ color, fontSize: 40 }}>{icon}</Box>
        </Box>
      </CardContent>
    </Card>
  );

  return (
    <Box>
      <Typography variant="h4" gutterBottom>
        Dashboard
      </Typography>

      <Grid container spacing={3} sx={{ mt: 1 }}>
        <Grid item xs={12} sm={6} md={3}>
          <StatCard
            title="Total Assets"
            value={stats.totalAssets}
            icon={<InventoryIcon fontSize="large" />}
            color="#1976d2"
          />
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <StatCard
            title="Available"
            value={stats.availableAssets}
            icon={<InventoryIcon fontSize="large" />}
            color="#4caf50"
          />
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <StatCard
            title="Issued"
            value={stats.issuedAssets}
            icon={<SwapHorizIcon fontSize="large" />}
            color="#ff9800"
          />
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <StatCard
            title="Active Transactions"
            value={stats.pendingTransactions}
            icon={<BuildIcon fontSize="large" />}
            color="#2196f3"
          />
        </Grid>

        <Grid item xs={12} md={6}>
          <Paper sx={{ p: 3 }}>
            <Typography variant="h6" gutterBottom>
              Asset Status Distribution
            </Typography>
            <Box sx={{ height: 300, display: 'flex', justifyContent: 'center', alignItems: 'center' }}>
              <Doughnut data={statusData} options={{ maintainAspectRatio: false }} />
            </Box>
          </Paper>
        </Grid>

        <Grid item xs={12} md={6}>
          <Paper sx={{ p: 3 }}>
            <Typography variant="h6" gutterBottom>
              Recent Activity
            </Typography>
            <Typography variant="body2" color="text.secondary">
              Activity feed will be displayed here
            </Typography>
          </Paper>
        </Grid>
      </Grid>
    </Box>
  );
};

export default Dashboard;

