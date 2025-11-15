import React, { useEffect, useState } from 'react';
import {
  Box,
  Typography,
  TextField,
  Button,
  Grid,
  Card,
  CardContent,
  CardActions,
  Chip,
  CircularProgress,
  Pagination,
  MenuItem,
  Select,
  FormControl,
  InputLabel,
} from '@mui/material';
import { Add as AddIcon, Search as SearchIcon, QrCodeScanner as QrCodeScannerIcon } from '@mui/icons-material';
import { useNavigate } from 'react-router-dom';
import { assetsAPI, departmentsAPI } from '../api/api';
import { useAuth } from '../context/AuthContext';

const AssetList = () => {
  const [assets, setAssets] = useState([]);
  const [departments, setDepartments] = useState([]);
  const [loading, setLoading] = useState(true);
  const [page, setPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [search, setSearch] = useState('');
  const [departmentFilter, setDepartmentFilter] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const navigate = useNavigate();
  const { user } = useAuth();

  useEffect(() => {
    fetchDepartments();
    fetchAssets();
  }, [page, departmentFilter, statusFilter]);

  const fetchDepartments = async () => {
    try {
      const response = await departmentsAPI.getAll();
      setDepartments(response.data.data);
    } catch (error) {
      console.error('Failed to fetch departments:', error);
    }
  };

  const fetchAssets = async () => {
    try {
      setLoading(true);
      const params = {
        page,
        limit: 12,
        ...(departmentFilter && { departmentId: departmentFilter }),
        ...(statusFilter && { status: statusFilter }),
        ...(search && { search }),
      };
      const response = await assetsAPI.getAll(params);
      setAssets(response.data.data);
      setTotalPages(response.data.pagination?.pages || 1);
    } catch (error) {
      console.error('Failed to fetch assets:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleSearch = () => {
    setPage(1);
    fetchAssets();
  };

  const getStatusColor = (status) => {
    const colors = {
      Available: 'success',
      Issued: 'warning',
      Maintenance: 'error',
      Disposed: 'default',
    };
    return colors[status] || 'default';
  };

  const canAddAsset = ['Admin', 'DepartmentHead', 'LabManager'].includes(user?.role);

  return (
    <Box>
      <Box display="flex" justifyContent="space-between" alignItems="center" mb={3}>
        <Typography variant="h4">Assets</Typography>
        {canAddAsset && (
          <Button
            variant="contained"
            startIcon={<AddIcon />}
            onClick={() => navigate('/assets/add')}
          >
            Add Asset
          </Button>
        )}
      </Box>

      <Box display="flex" gap={2} mb={3} flexWrap="wrap">
        <TextField
          placeholder="Search assets..."
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          onKeyPress={(e) => e.key === 'Enter' && handleSearch()}
          InputProps={{
            startAdornment: <SearchIcon sx={{ mr: 1, color: 'text.secondary' }} />,
          }}
          sx={{ flexGrow: 1, minWidth: 200 }}
        />
        <FormControl sx={{ minWidth: 150 }}>
          <InputLabel>Department</InputLabel>
          <Select
            value={departmentFilter}
            label="Department"
            onChange={(e) => setDepartmentFilter(e.target.value)}
          >
            <MenuItem value="">All</MenuItem>
            {departments.map((dept) => (
              <MenuItem key={dept.id} value={dept.id}>
                {dept.name}
              </MenuItem>
            ))}
          </Select>
        </FormControl>
        <FormControl sx={{ minWidth: 150 }}>
          <InputLabel>Status</InputLabel>
          <Select
            value={statusFilter}
            label="Status"
            onChange={(e) => setStatusFilter(e.target.value)}
          >
            <MenuItem value="">All</MenuItem>
            <MenuItem value="Available">Available</MenuItem>
            <MenuItem value="Issued">Issued</MenuItem>
            <MenuItem value="Maintenance">Maintenance</MenuItem>
            <MenuItem value="Disposed">Disposed</MenuItem>
          </Select>
        </FormControl>
        <Button variant="outlined" onClick={handleSearch}>
          Search
        </Button>
      </Box>

      {loading ? (
        <Box display="flex" justifyContent="center" p={4}>
          <CircularProgress />
        </Box>
      ) : (
        <>
          <Grid container spacing={3}>
            {assets.map((asset) => (
              <Grid item xs={12} sm={6} md={4} key={asset.id}>
                <Card>
                  <CardContent>
                    <Box display="flex" justifyContent="space-between" alignItems="start" mb={2}>
                      <Typography variant="h6">{asset.name}</Typography>
                      <Chip
                        label={asset.status}
                        color={getStatusColor(asset.status)}
                        size="small"
                      />
                    </Box>
                    <Typography variant="body2" color="text.secondary" gutterBottom>
                      Code: {asset.assetCode}
                    </Typography>
                    {asset.department && (
                      <Typography variant="body2" color="text.secondary">
                        Department: {asset.department.name}
                      </Typography>
                    )}
                    {asset.category && (
                      <Typography variant="body2" color="text.secondary">
                        Category: {asset.category.name}
                      </Typography>
                    )}
                  </CardContent>
                  <CardActions>
                    <Button size="small" onClick={() => navigate(`/assets/${asset.id}`)}>
                      View Details
                    </Button>
                    <Button
                      size="small"
                      startIcon={<QrCodeScannerIcon />}
                      onClick={() => navigate('/scanner')}
                    >
                      Scan
                    </Button>
                  </CardActions>
                </Card>
              </Grid>
            ))}
          </Grid>

          {assets.length === 0 && (
            <Box textAlign="center" p={4}>
              <Typography variant="h6" color="text.secondary">
                No assets found
              </Typography>
            </Box>
          )}

          {totalPages > 1 && (
            <Box display="flex" justifyContent="center" mt={4}>
              <Pagination
                count={totalPages}
                page={page}
                onChange={(e, value) => setPage(value)}
                color="primary"
              />
            </Box>
          )}
        </>
      )}
    </Box>
  );
};

export default AssetList;

