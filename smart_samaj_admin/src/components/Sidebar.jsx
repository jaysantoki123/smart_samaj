import React from 'react';
import {
  LayoutDashboard,
  CalendarCheck,
  CreditCard,
  Building2,
  Megaphone,
  BarChart3,
  Settings,
  LogOut,
  ShieldCheck,
  CalendarDays,
  Users,
  UserCircle
} from 'lucide-react';
import { useAuth } from '../context/AuthContext';

const NAV_ITEMS = [
  { id: 'dashboard', label: 'Dashboard', icon: LayoutDashboard },
  { id: 'calendar', label: 'Hall Calendar', icon: CalendarDays },
  { id: 'bookings', label: 'Hall Bookings', icon: CalendarCheck },
  { id: 'payments', label: 'Payment Approvals', icon: CreditCard },
  { id: 'sections', label: 'Halls & Sections', icon: Building2 },
  { id: 'members', label: 'Member Directory', icon: Users },
  { id: 'notices', label: 'Notices & Circulars', icon: Megaphone },
  { id: 'reports', label: 'Financial Reports', icon: BarChart3 },
  { id: 'profile', label: 'Admin Profile', icon: UserCircle },
  { id: 'settings', label: 'Trust Settings', icon: Settings },
];

export default function Sidebar({ currentPage, setCurrentPage }) {
  const { user, logout } = useAuth();

  return (
    <aside className="sidebar">
      <div className="sidebar-header">
        <div className="brand-icon">
          <ShieldCheck size={24} />
        </div>
        <div>
          <div className="brand-title">Smart Samaj</div>
          <div className="brand-subtitle">Admin Control Panel</div>
        </div>
      </div>

      <nav className="sidebar-nav">
        {NAV_ITEMS.map((item) => {
          const Icon = item.icon;
          const isActive = currentPage === item.id;
          return (
            <button
              key={item.id}
              onClick={() => setCurrentPage(item.id)}
              className={`nav-item ${isActive ? 'active' : ''}`}
            >
              <Icon size={19} />
              <span>{item.label}</span>
            </button>
          );
        })}
      </nav>

      <div className="sidebar-footer">
        <div
          className="user-badge"
          style={{
            marginBottom: '12px',
            cursor: 'pointer',
            backgroundColor: currentPage === 'profile' ? 'rgba(37, 99, 235, 0.2)' : 'transparent',
            transition: 'background-color 0.15s ease'
          }}
          onClick={() => setCurrentPage('profile')}
          title="Click to view & edit admin profile"
        >
          <div className="user-avatar" style={{ background: currentPage === 'profile' ? '#2563eb' : '#334155', color: '#fff' }}>
            {user?.name ? user.name.charAt(0).toUpperCase() : 'A'}
          </div>
          <div style={{ overflow: 'hidden' }}>
            <div style={{ color: '#fff', fontSize: '0.88rem', fontWeight: 600, whiteSpace: 'nowrap', textOverflow: 'ellipsis', overflow: 'hidden' }}>
              {user?.name || 'Administrator'}
            </div>
            <div style={{ color: '#94a3b8', fontSize: '0.75rem' }}>
              {user?.mobile_number || '9999999999'} • Edit Profile
            </div>
          </div>
        </div>

        <button
          onClick={logout}
          className="nav-item"
          style={{ color: '#f87171' }}
        >
          <LogOut size={18} />
          <span>Sign Out</span>
        </button>
      </div>
    </aside>
  );
}
