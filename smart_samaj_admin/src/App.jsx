import React, { useState } from 'react';
import { useAuth } from './context/AuthContext';
import Sidebar from './components/Sidebar';
import Header from './components/Header';
import Login from './pages/Login';
import Dashboard from './pages/Dashboard';
import CalendarView from './pages/CalendarView';
import Bookings from './pages/Bookings';
import Payments from './pages/Payments';
import HallSections from './pages/HallSections';
import Members from './pages/Members';
import Notices from './pages/Notices';
import Reports from './pages/Reports';
import Settings from './pages/Settings';
import Profile from './pages/Profile';

const PAGE_TITLES = {
  dashboard: 'Executive Dashboard',
  calendar: 'Hall Occupancy Calendar',
  bookings: 'Community Hall Bookings',
  payments: 'Payment Verifications',
  sections: 'Facilities & Tariffs',
  members: 'Community Members Directory',
  notices: 'Samaj Announcements',
  reports: 'Financial Reports',
  profile: 'Administrator Profile Management',
  settings: 'System & Trust Settings'
};

export default function App() {
  const { isAuthenticated } = useAuth();
  const [currentPage, setCurrentPageState] = useState('dashboard');
  const [pageParams, setPageParams] = useState({});
  const [refreshing, setRefreshing] = useState(false);
  const [refreshKey, setRefreshKey] = useState(0);

  const navigateTo = (page, params = {}) => {
    setCurrentPageState(page);
    setPageParams(params);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  if (!isAuthenticated) {
    return <Login />;
  }

  const handleRefresh = () => {
    setRefreshing(true);
    setRefreshKey(prev => prev + 1);
    setTimeout(() => setRefreshing(false), 500);
  };

  const renderContent = () => {
    switch (currentPage) {
      case 'dashboard':
        return <Dashboard key={refreshKey} navigateTo={navigateTo} />;
      case 'calendar':
        return <CalendarView key={refreshKey} navigateTo={navigateTo} />;
      case 'bookings':
        return <Bookings key={refreshKey} initialTab={pageParams.tab || 'all'} navigateTo={navigateTo} />;
      case 'payments':
        return <Payments key={refreshKey} initialFilter={pageParams.status || 'all'} navigateTo={navigateTo} />;
      case 'sections':
        return <HallSections key={refreshKey} navigateTo={navigateTo} />;
      case 'members':
        return <Members key={refreshKey} navigateTo={navigateTo} />;
      case 'notices':
        return <Notices key={refreshKey} navigateTo={navigateTo} />;
      case 'reports':
        return <Reports key={refreshKey} navigateTo={navigateTo} />;
      case 'profile':
        return <Profile key={refreshKey} navigateTo={navigateTo} />;
      case 'settings':
        return <Settings key={refreshKey} navigateTo={navigateTo} />;
      default:
        return <Dashboard navigateTo={navigateTo} />;
    }
  };

  return (
    <div className="admin-layout">
      <Sidebar currentPage={currentPage} setCurrentPage={navigateTo} />
      <div className="main-wrapper">
        <Header
          pageTitle={PAGE_TITLES[currentPage] || 'Admin Portal'}
          onRefresh={handleRefresh}
          refreshing={refreshing}
          navigateTo={navigateTo}
        />
        <main className="content-container">
          {renderContent()}
        </main>
      </div>
    </div>
  );
}
