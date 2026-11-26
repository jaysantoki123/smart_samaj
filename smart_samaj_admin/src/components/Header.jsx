import React from 'react';
import { Bell, RefreshCw, ExternalLink, User } from 'lucide-react';
import { useAuth } from '../context/AuthContext';

export default function Header({ pageTitle, onRefresh, refreshing, navigateTo }) {
  const { user } = useAuth();

  return (
    <header className="top-header">
      <div>
        <h1 className="page-title">{pageTitle}</h1>
      </div>

      <div style={{ display: 'flex', alignItems: 'center', gap: '14px' }}>
        {onRefresh && (
          <button
            onClick={onRefresh}
            disabled={refreshing}
            className="btn btn-secondary btn-sm"
            title="Refresh Data"
          >
            <RefreshCw size={15} className={refreshing ? 'spin' : ''} />
            <span>Refresh</span>
          </button>
        )}

        <div style={{
          display: 'flex',
          alignItems: 'center',
          gap: '8px',
          padding: '6px 14px',
          background: '#f1f5f9',
          borderRadius: '9999px',
          fontSize: '0.82rem',
          fontWeight: 600,
          color: '#334155'
        }}>
          <span style={{
            width: '8px',
            height: '8px',
            borderRadius: '50%',
            backgroundColor: '#16a34a'
          }}></span>
          <span>API: Connected (Port 5000)</span>
        </div>

        {navigateTo && (
          <button
            onClick={() => navigateTo('profile')}
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '8px',
              padding: '5px 12px 5px 6px',
              background: '#ffffff',
              border: '1px solid var(--border)',
              borderRadius: '9999px',
              cursor: 'pointer',
              transition: 'all 0.15s ease'
            }}
            title="Manage Admin Profile"
          >
            <div style={{
              width: '26px',
              height: '26px',
              borderRadius: '50%',
              background: '#2563eb',
              color: '#ffffff',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              fontWeight: 700,
              fontSize: '0.78rem'
            }}>
              {user?.name ? user.name.charAt(0).toUpperCase() : 'A'}
            </div>
            <span style={{ fontSize: '0.84rem', fontWeight: 600, color: '#0f172a' }}>
              {user?.name ? user.name.split(' ')[0] : 'Admin'}
            </span>
          </button>
        )}
      </div>
    </header>
  );
}
