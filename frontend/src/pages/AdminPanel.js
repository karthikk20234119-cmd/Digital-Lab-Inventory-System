import React, { useState } from 'react';
import {
  Box,
  Typography,
  Paper,
  Tabs,
  Tab,
  Alert,
} from '@mui/material';
import ProtectedRoute from '../components/ProtectedRoute';

const AdminPanel = () => {
  const [tab, setTab] = useState(0);

  return (
    <ProtectedRoute requiredRole="Admin">
      <Box>
        <Typography variant="h4" gutterBottom>
          Admin Panel
        </Typography>

        <Paper sx={{ p: 3, mt: 2 }}>
          <Tabs value={tab} onChange={(e, newValue) => setTab(newValue)}>
            <Tab label="Users" />
            <Tab label="Departments" />
            <Tab label="Categories" />
            <Tab label="Settings" />
          </Tabs>

          <Box sx={{ mt: 3 }}>
            <Alert severity="info">
              Admin panel features coming soon. Use API endpoints for user and department management.
            </Alert>
          </Box>
        </Paper>
      </Box>
    </ProtectedRoute>
  );
};

export default AdminPanel;
