import React, { useEffect } from 'react';
import {
  Box,
  Typography,
  Paper,
  List,
  ListItem,
  ListItemText,
  ListItemSecondaryAction,
  IconButton,
  Button,
  Chip,
  Alert,
} from '@mui/material';
import { Delete as DeleteIcon, CheckCircle as CheckCircleIcon } from '@mui/icons-material';
import { useNotifications } from '../hooks/useNotifications';
import { format } from 'date-fns';

const Notifications = () => {
  const {
    notifications,
    loading,
    markAsRead,
    markAllAsRead,
    fetchNotifications,
  } = useNotifications();

  useEffect(() => {
    fetchNotifications();
  }, []);

  const getTypeColor = (type) => {
    const colors = {
      LowStock: 'warning',
      MaintenanceReminder: 'info',
      OverdueAsset: 'error',
      WarrantyExpiry: 'error',
      AssetIssue: 'success',
      AssetReturn: 'success',
      System: 'default',
    };
    return colors[type] || 'default';
  };

  return (
    <Box>
      <Box display="flex" justifyContent="space-between" alignItems="center" mb={3}>
        <Typography variant="h4">Notifications</Typography>
        {notifications.filter(n => !n.isRead).length > 0 && (
          <Button
            variant="outlined"
            startIcon={<CheckCircleIcon />}
            onClick={markAllAsRead}
          >
            Mark All as Read
          </Button>
        )}
      </Box>

      {loading ? (
        <Box display="flex" justifyContent="center" p={4}>
          <Typography>Loading notifications...</Typography>
        </Box>
      ) : notifications.length === 0 ? (
        <Alert severity="info">No notifications</Alert>
      ) : (
        <Paper>
          <List>
            {notifications.map((notification) => (
              <ListItem
                key={notification.id}
                sx={{
                  bgcolor: notification.isRead ? 'background.paper' : 'action.hover',
                  borderLeft: notification.isRead ? 'none' : '4px solid',
                  borderLeftColor: 'primary.main',
                }}
              >
                <ListItemText
                  primary={
                    <Box display="flex" alignItems="center" gap={1}>
                      <Typography variant="subtitle1">{notification.title}</Typography>
                      <Chip
                        label={notification.type}
                        size="small"
                        color={getTypeColor(notification.type)}
                      />
                    </Box>
                  }
                  secondary={
                    <>
                      <Typography variant="body2" color="text.secondary">
                        {notification.message}
                      </Typography>
                      <Typography variant="caption" color="text.secondary">
                        {format(new Date(notification.createdAt), 'PPp')}
                      </Typography>
                    </>
                  }
                />
                <ListItemSecondaryAction>
                  {!notification.isRead && (
                    <IconButton
                      edge="end"
                      onClick={() => markAsRead(notification.id)}
                      sx={{ mr: 1 }}
                    >
                      <CheckCircleIcon />
                    </IconButton>
                  )}
                </ListItemSecondaryAction>
              </ListItem>
            ))}
          </List>
        </Paper>
      )}
    </Box>
  );
};

export default Notifications;

