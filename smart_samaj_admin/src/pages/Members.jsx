import React, { useState, useEffect } from 'react';
import api from '../services/api';
import { useAuth } from '../context/AuthContext';
import { 
  Users, 
  Search, 
  RefreshCw, 
  Phone, 
  ShieldCheck, 
  UserCheck, 
  UserCog, 
  Shield, 
  AlertCircle, 
  CheckCircle2,
  Calendar,
  Edit2,
  Languages,
  User
} from 'lucide-react';
import Modal from '../components/Modal';
import Pagination from '../components/Pagination';

export default function Members() {
  const { user: currentUser } = useAuth();
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [roleFilter, setRoleFilter] = useState('all'); // 'all' | 'admin' | 'user'
  
  // Pagination
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(10);

  // Modal State for Role Management
  const [roleModalOpen, setRoleModalOpen] = useState(false);
  const [selectedUser, setSelectedUser] = useState(null);
  const [targetRole, setTargetRole] = useState('user');
  const [savingRole, setSavingRole] = useState(false);
  const [feedback, setFeedback] = useState(null); // { type: 'success' | 'error', message: '' }

  // Modal State for Member Profile Management
  const [profileModalOpen, setProfileModalOpen] = useState(false);
  const [profileUser, setProfileUser] = useState(null);
  const [profileFormData, setProfileFormData] = useState({ name: '', mobile_number: '', preferred_language: 'gu' });
  const [savingProfile, setSavingProfile] = useState(false);
  const [profileFeedback, setProfileFeedback] = useState(null);

  const fetchUsers = async () => {
    try {
      setLoading(true);
      const res = await api.get('/admin/users', { params: { search: searchTerm } });
      if (res.data?.success) {
        const list = res.data.data?.users || [];
        setUsers(list);
      }
    } catch (err) {
      console.error('Failed to load members:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchUsers();
  }, []);

  const handleSearch = (e) => {
    e.preventDefault();
    setPage(1);
    fetchUsers();
  };

  // Role Management Handlers
  const openRoleModal = (u) => {
    setSelectedUser(u);
    setTargetRole(u.role || 'user');
    setRoleModalOpen(true);
    setFeedback(null);
  };

  const closeRoleModal = () => {
    setRoleModalOpen(false);
    setSelectedUser(null);
    setSavingRole(false);
  };

  const handleSaveRole = async () => {
    if (!selectedUser) return;
    
    // Check self-demotion
    if (currentUser && currentUser.id === selectedUser.id && targetRole !== 'admin') {
      alert('You cannot revoke your own administrator privileges to prevent lockout.');
      return;
    }

    try {
      setSavingRole(true);
      const res = await api.put(`/admin/users/${selectedUser.id}/role`, {
        role: targetRole
      });

      if (res.data?.success) {
        setFeedback({
          type: 'success',
          message: res.data.message || `Role updated successfully to ${targetRole === 'admin' ? 'Trustee / Admin' : 'Samaj Member'}`
        });

        // Update local state immediately
        setUsers(prev => prev.map(u => u.id === selectedUser.id ? { ...u, role: targetRole } : u));

        setTimeout(() => {
          closeRoleModal();
        }, 1200);
      } else {
        setFeedback({
          type: 'error',
          message: res.data?.message || 'Failed to update role'
        });
      }
    } catch (err) {
      console.error('Role update error:', err);
      setFeedback({
        type: 'error',
        message: err.response?.data?.message || 'Error occurred while updating user role'
      });
    } finally {
      setSavingRole(false);
    }
  };

  // Member Profile Management Handlers
  const openEditProfileModal = (u) => {
    setProfileUser(u);
    setProfileFormData({
      name: u.name || '',
      mobile_number: u.mobile_number || '',
      preferred_language: u.preferred_language || 'gu'
    });
    setProfileFeedback(null);
    setProfileModalOpen(true);
  };

  const closeProfileModal = () => {
    setProfileModalOpen(false);
    setProfileUser(null);
    setSavingProfile(false);
  };

  const handleSaveProfile = async (e) => {
    e.preventDefault();
    if (!profileUser) return;

    if (!profileFormData.name.trim()) {
      setProfileFeedback({ type: 'error', message: 'Member name cannot be blank.' });
      return;
    }

    try {
      setSavingProfile(true);
      setProfileFeedback(null);

      const res = await api.put(`/admin/users/${profileUser.id}/profile`, profileFormData);
      if (res.data?.success) {
        setProfileFeedback({
          type: 'success',
          message: res.data.message || 'Member profile updated successfully!'
        });

        // Update local user record
        const updated = res.data.data?.user;
        if (updated) {
          setUsers(prev => prev.map(u => u.id === profileUser.id ? { ...u, ...updated } : u));
        }

        setTimeout(() => {
          closeProfileModal();
        }, 1200);
      } else {
        setProfileFeedback({
          type: 'error',
          message: res.data?.message || 'Failed to update member profile.'
        });
      }
    } catch (err) {
      console.error('Error updating member profile:', err);
      setProfileFeedback({
        type: 'error',
        message: err.response?.data?.message || 'Failed to update member profile.'
      });
    } finally {
      setSavingProfile(false);
    }
  };

  // Filtered users
  const filteredUsers = users.filter((u) => {
    if (roleFilter !== 'all' && u.role !== roleFilter) {
      return false;
    }
    if (searchTerm.trim()) {
      const q = searchTerm.toLowerCase();
      const matchName = (u.name || '').toLowerCase().includes(q);
      const matchMobile = (u.mobile_number || '').includes(q);
      if (!matchName && !matchMobile) return false;
    }
    return true;
  });

  // Role Counts
  const totalCount = users.length;
  const adminCount = users.filter(u => u.role === 'admin').length;
  const memberCount = users.filter(u => u.role !== 'admin').length;

  const paginatedUsers = filteredUsers.slice((page - 1) * pageSize, page * pageSize);

  return (
    <div>
      {/* Top Stat Cards for Role Overview */}
      <div className="stats-grid" style={{ marginBottom: '24px' }}>
        <div className="stat-card">
          <div className="stat-icon" style={{ background: '#f1f5f9', color: '#0f172a' }}>
            <Users size={22} />
          </div>
          <div className="stat-info">
            <span className="stat-label">Total Community Users</span>
            <div className="stat-value">{totalCount}</div>
            <span style={{ fontSize: '0.8rem', color: '#64748b' }}>Registered Samaj accounts</span>
          </div>
        </div>

        <div className="stat-card">
          <div className="stat-icon" style={{ background: '#dbeafe', color: '#2563eb' }}>
            <ShieldCheck size={22} />
          </div>
          <div className="stat-info">
            <span className="stat-label">Trustees & Administrators</span>
            <div className="stat-value">{adminCount}</div>
            <span style={{ fontSize: '0.8rem', color: '#2563eb', fontWeight: 600 }}>Full admin privileges</span>
          </div>
        </div>

        <div className="stat-card">
          <div className="stat-icon" style={{ background: '#dcfce7', color: '#16a34a' }}>
            <UserCheck size={22} />
          </div>
          <div className="stat-info">
            <span className="stat-label">Samaj Members</span>
            <div className="stat-value">{memberCount}</div>
            <span style={{ fontSize: '0.8rem', color: '#16a34a', fontWeight: 600 }}>Standard community access</span>
          </div>
        </div>
      </div>

      <div className="table-card">
        {/* Table Header */}
        <div className="table-header">
          <div>
            <h2 className="table-title">Community Members & Role Management</h2>
            <p style={{ color: '#64748b', fontSize: '0.85rem' }}>
              Manage member profiles, view registration details, and assign Trustee / Administrator roles
            </p>
          </div>

          <div style={{ display: 'flex', gap: '12px' }}>
            <form onSubmit={handleSearch} style={{ display: 'flex', gap: '8px' }}>
              <input
                type="text"
                className="form-input"
                style={{ width: '260px', height: '38px' }}
                placeholder="Search by name or mobile..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
              />
              <button type="submit" className="btn btn-secondary btn-sm">
                <Search size={14} /> Search
              </button>
            </form>
            <button 
              onClick={() => { setSearchTerm(''); setPage(1); fetchUsers(); }} 
              className="btn btn-secondary btn-sm"
              title="Refresh Members"
            >
              <RefreshCw size={15} />
            </button>
          </div>
        </div>

        {/* Role Filter Tabs */}
        <div className="tabs-container">
          <button
            className={`tab-btn ${roleFilter === 'all' ? 'active' : ''}`}
            onClick={() => { setRoleFilter('all'); setPage(1); }}
          >
            All Members ({totalCount})
          </button>
          <button
            className={`tab-btn ${roleFilter === 'admin' ? 'active' : ''}`}
            onClick={() => { setRoleFilter('admin'); setPage(1); }}
          >
            Trustees & Admins ({adminCount})
          </button>
          <button
            className={`tab-btn ${roleFilter === 'user' ? 'active' : ''}`}
            onClick={() => { setRoleFilter('user'); setPage(1); }}
          >
            Samaj Members ({memberCount})
          </button>
        </div>

        {/* Table Content */}
        <div className="table-responsive">
          <table className="data-table">
            <thead>
              <tr>
                <th>Member ID</th>
                <th>Member Details</th>
                <th>Mobile Number</th>
                <th>Assigned Role</th>
                <th>Language</th>
                <th>Joined Date</th>
                <th style={{ textAlign: 'center' }}>Actions</th>
              </tr>
            </thead>
            <tbody>
              {filteredUsers.length === 0 ? (
                <tr>
                  <td colSpan={7} style={{ textAlign: 'center', padding: '40px', color: '#64748b' }}>
                    {loading ? 'Loading member records...' : 'No community members match current role and search criteria.'}
                  </td>
                </tr>
              ) : (
                paginatedUsers.map((u) => {
                  const isCurrentAdmin = currentUser && currentUser.id === u.id;
                  return (
                    <tr key={u.id}>
                      <td>
                        <span style={{ fontWeight: 700, color: '#64748b' }}>
                          #{u.id}
                        </span>
                      </td>
                      <td>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                          <div style={{
                            width: '34px',
                            height: '34px',
                            borderRadius: '50%',
                            background: u.role === 'admin' ? '#dbeafe' : '#f1f5f9',
                            color: u.role === 'admin' ? '#1d4ed8' : '#334155',
                            display: 'flex',
                            alignItems: 'center',
                            justifyContent: 'center',
                            fontWeight: 700,
                            fontSize: '0.84rem'
                          }}>
                            {u.name ? u.name.charAt(0).toUpperCase() : 'M'}
                          </div>
                          <div>
                            <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                              <strong style={{ color: '#0f172a' }}>{u.name || 'Samaj Member'}</strong>
                              {isCurrentAdmin && (
                                <span style={{
                                  fontSize: '0.7rem',
                                  background: '#e0e7ff',
                                  color: '#4338ca',
                                  padding: '1px 6px',
                                  borderRadius: '4px',
                                  fontWeight: 600
                                }}>
                                  You
                                </span>
                              )}
                            </div>
                            <span style={{ fontSize: '0.75rem', color: '#94a3b8' }}>ID: {u.id}</span>
                          </div>
                        </div>
                      </td>
                      <td>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '6px', fontFamily: 'monospace', fontWeight: 600 }}>
                          <Phone size={14} color="#64748b" />
                          <span>{u.mobile_number}</span>
                        </div>
                      </td>
                      <td>
                        {u.role === 'admin' ? (
                          <span className="badge badge-approved" style={{ display: 'inline-flex', alignItems: 'center', gap: '5px' }}>
                            <ShieldCheck size={14} /> Trustee / Admin
                          </span>
                        ) : (
                          <span className="badge badge-confirmed" style={{ display: 'inline-flex', alignItems: 'center', gap: '5px' }}>
                            <UserCheck size={14} /> Samaj Member
                          </span>
                        )}
                      </td>
                      <td>
                        <span style={{ textTransform: 'uppercase', fontSize: '0.82rem', fontWeight: 600, color: '#475569' }}>
                          {u.preferred_language || 'gu'}
                        </span>
                      </td>
                      <td>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '5px', fontSize: '0.85rem', color: '#64748b' }}>
                          <Calendar size={13} />
                          <span>{u.created_at ? new Date(u.created_at).toLocaleDateString() : 'Active'}</span>
                        </div>
                      </td>
                      <td style={{ textAlign: 'center' }}>
                        <div style={{ display: 'inline-flex', gap: '6px' }}>
                          <button
                            onClick={() => openEditProfileModal(u)}
                            className="btn btn-secondary btn-sm"
                            style={{
                              padding: '5px 10px',
                              fontSize: '0.8rem',
                              display: 'inline-flex',
                              alignItems: 'center',
                              gap: '5px'
                            }}
                            title="Edit Member Profile"
                          >
                            <Edit2 size={13} color="#2563eb" />
                            <span>Profile</span>
                          </button>

                          <button
                            onClick={() => openRoleModal(u)}
                            className="btn btn-secondary btn-sm"
                            style={{
                              padding: '5px 10px',
                              fontSize: '0.8rem',
                              display: 'inline-flex',
                              alignItems: 'center',
                              gap: '5px'
                            }}
                            title="Manage Member Role"
                          >
                            <UserCog size={13} color="#16a34a" />
                            <span>Role</span>
                          </button>
                        </div>
                      </td>
                    </tr>
                  );
                })
              )}
            </tbody>
          </table>
        </div>

        {/* Pagination */}
        <Pagination
          currentPage={page}
          totalItems={filteredUsers.length}
          pageSize={pageSize}
          onPageChange={setPage}
          onPageSizeChange={setPageSize}
          pageSizeOptions={[5, 10, 20, 50]}
        />
      </div>

      {/* Member Profile Edit Modal */}
      <Modal
        isOpen={profileModalOpen}
        onClose={closeProfileModal}
        title={`Member Profile Management - ${profileUser?.name || 'Member'}`}
        footer={
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '10px', width: '100%' }}>
            <button
              type="button"
              onClick={closeProfileModal}
              className="btn btn-secondary"
              disabled={savingProfile}
            >
              Cancel
            </button>
            <button
              type="button"
              onClick={handleSaveProfile}
              className="btn btn-primary"
              disabled={savingProfile}
            >
              {savingProfile ? 'Saving Changes...' : 'Save Profile Details'}
            </button>
          </div>
        }
      >
        {profileUser && (
          <div>
            {profileFeedback && (
              <div style={{
                padding: '12px 16px',
                borderRadius: '8px',
                marginBottom: '16px',
                display: 'flex',
                alignItems: 'center',
                gap: '8px',
                background: profileFeedback.type === 'success' ? '#dcfce7' : '#fee2e2',
                color: profileFeedback.type === 'success' ? '#166534' : '#991b1b',
                fontSize: '0.88rem',
                fontWeight: 600
              }}>
                {profileFeedback.type === 'success' ? <CheckCircle2 size={18} /> : <AlertCircle size={18} />}
                <span>{profileFeedback.message}</span>
              </div>
            )}

            <form onSubmit={handleSaveProfile}>
              <div className="form-group" style={{ marginBottom: '16px' }}>
                <label className="form-label" style={{ fontWeight: 600 }}>
                  Member Full Name
                </label>
                <input
                  type="text"
                  className="form-input"
                  value={profileFormData.name}
                  onChange={(e) => setProfileFormData({ ...profileFormData, name: e.target.value })}
                  placeholder="e.g. Rameshbhai Patel"
                  required
                />
              </div>

              <div className="form-group" style={{ marginBottom: '16px' }}>
                <label className="form-label" style={{ fontWeight: 600 }}>
                  Mobile Number
                </label>
                <input
                  type="text"
                  className="form-input"
                  value={profileFormData.mobile_number}
                  onChange={(e) => setProfileFormData({ ...profileFormData, mobile_number: e.target.value })}
                  placeholder="10-digit mobile number"
                  required
                />
                <span style={{ fontSize: '0.75rem', color: '#64748b', display: 'block', marginTop: '4px' }}>
                  Used for OTP verification and Samaj SMS notifications.
                </span>
              </div>

              <div className="form-group" style={{ marginBottom: '16px' }}>
                <label className="form-label" style={{ fontWeight: 600 }}>
                  Preferred Language (ભાષા)
                </label>
                <select
                  className="form-input"
                  value={profileFormData.preferred_language}
                  onChange={(e) => setProfileFormData({ ...profileFormData, preferred_language: e.target.value })}
                >
                  <option value="gu">ગુજરાતી (Gujarati)</option>
                  <option value="hi">हिन्दी (Hindi)</option>
                  <option value="en">English</option>
                </select>
              </div>

              <div style={{
                background: '#f8fafc',
                border: '1px solid #e2e8f0',
                borderRadius: '8px',
                padding: '12px 14px',
                fontSize: '0.82rem',
                color: '#64748b'
              }}>
                <div><strong>Account ID:</strong> #{profileUser.id}</div>
                <div><strong>Current Role:</strong> {profileUser.role === 'admin' ? 'Trustee / Admin' : 'Samaj Member'}</div>
                <div><strong>Registration Date:</strong> {profileUser.created_at ? new Date(profileUser.created_at).toLocaleString() : 'Active'}</div>
              </div>
            </form>
          </div>
        )}
      </Modal>

      {/* Role Management Modal */}
      <Modal
        isOpen={roleModalOpen}
        onClose={closeRoleModal}
        title={`User Role Assignment - ${selectedUser?.name || 'Member'}`}
        footer={
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '10px', width: '100%' }}>
            <button 
              type="button" 
              onClick={closeRoleModal} 
              className="btn btn-secondary"
              disabled={savingRole}
            >
              Cancel
            </button>
            <button 
              type="button" 
              onClick={handleSaveRole} 
              className="btn btn-primary"
              disabled={
                savingRole || 
                (currentUser && currentUser.id === selectedUser?.id && targetRole !== 'admin')
              }
            >
              {savingRole ? 'Updating Role...' : 'Save Role Changes'}
            </button>
          </div>
        }
      >
        {selectedUser && (
          <div>
            {/* Feedback alert */}
            {feedback && (
              <div style={{
                padding: '12px 16px',
                borderRadius: '8px',
                marginBottom: '16px',
                display: 'flex',
                alignItems: 'center',
                gap: '8px',
                background: feedback.type === 'success' ? '#dcfce7' : '#fee2e2',
                color: feedback.type === 'success' ? '#166534' : '#991b1b',
                fontSize: '0.88rem',
                fontWeight: 600
              }}>
                {feedback.type === 'success' ? <CheckCircle2 size={18} /> : <AlertCircle size={18} />}
                <span>{feedback.message}</span>
              </div>
            )}

            {/* Member Card Summary */}
            <div style={{
              background: '#f8fafc',
              border: '1px solid #e2e8f0',
              borderRadius: '8px',
              padding: '14px 16px',
              marginBottom: '20px',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between'
            }}>
              <div>
                <strong style={{ display: 'block', fontSize: '0.95rem', color: '#0f172a' }}>
                  {selectedUser.name || 'Samaj Member'}
                </strong>
                <span style={{ fontSize: '0.85rem', color: '#64748b' }}>
                  Mobile: {selectedUser.mobile_number} • ID: #{selectedUser.id}
                </span>
              </div>
              <div>
                <span style={{ fontSize: '0.78rem', color: '#64748b', display: 'block', marginBottom: '2px' }}>
                  Current Role:
                </span>
                {selectedUser.role === 'admin' ? (
                  <span className="badge badge-approved">Trustee / Admin</span>
                ) : (
                  <span className="badge badge-confirmed">Samaj Member</span>
                )}
              </div>
            </div>

            {/* Self-lockout notice if modifying self */}
            {currentUser && currentUser.id === selectedUser.id && (
              <div style={{
                padding: '12px 14px',
                background: '#eff6ff',
                border: '1px solid #bfdbfe',
                borderRadius: '8px',
                marginBottom: '18px',
                fontSize: '0.85rem',
                color: '#1e40af',
                display: 'flex',
                gap: '8px'
              }}>
                <AlertCircle size={18} style={{ flexShrink: 0, marginTop: '2px' }} />
                <span>
                  <strong>Active Session Account:</strong> You are currently logged in with this account.
                  To prevent administrative lockout, self-demotion from Administrator is restricted.
                </span>
              </div>
            )}

            <label style={{ display: 'block', fontWeight: 600, fontSize: '0.88rem', color: '#334155', marginBottom: '10px' }}>
              Select System Role:
            </label>

            {/* Role Options */}
            <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
              {/* Samaj Member Role */}
              <div
                onClick={() => setTargetRole('user')}
                style={{
                  border: `2px solid ${targetRole === 'user' ? '#16a34a' : '#e2e8f0'}`,
                  borderRadius: '8px',
                  padding: '14px 16px',
                  cursor: 'pointer',
                  background: targetRole === 'user' ? '#f0fdf4' : 'white',
                  transition: 'all 0.15s ease'
                }}
              >
                <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '4px' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                    <UserCheck size={18} color={targetRole === 'user' ? '#16a34a' : '#64748b'} />
                    <strong style={{ color: targetRole === 'user' ? '#166534' : '#0f172a' }}>
                      Samaj Member (`user`)
                    </strong>
                  </div>
                  <input
                    type="radio"
                    name="roleSelection"
                    checked={targetRole === 'user'}
                    onChange={() => setTargetRole('user')}
                  />
                </div>
                <p style={{ margin: 0, fontSize: '0.82rem', color: '#64748b', paddingLeft: '26px' }}>
                  Standard member access. Can submit hall reservations, upload payment receipts, and receive Samaj notices via the mobile app.
                </p>
              </div>

              {/* Trustee / Admin Role */}
              <div
                onClick={() => setTargetRole('admin')}
                style={{
                  border: `2px solid ${targetRole === 'admin' ? '#2563eb' : '#e2e8f0'}`,
                  borderRadius: '8px',
                  padding: '14px 16px',
                  cursor: 'pointer',
                  background: targetRole === 'admin' ? '#eff6ff' : 'white',
                  transition: 'all 0.15s ease'
                }}
              >
                <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '4px' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                    <ShieldCheck size={18} color={targetRole === 'admin' ? '#2563eb' : '#64748b'} />
                    <strong style={{ color: targetRole === 'admin' ? '#1e40af' : '#0f172a' }}>
                      Trustee / Administrator (`admin`)
                    </strong>
                  </div>
                  <input
                    type="radio"
                    name="roleSelection"
                    checked={targetRole === 'admin'}
                    onChange={() => setTargetRole('admin')}
                  />
                </div>
                <p style={{ margin: 0, fontSize: '0.82rem', color: '#64748b', paddingLeft: '26px' }}>
                  Privileged access to the Admin Web Portal. Can approve/reject hall bookings, audit transactions, update hall tariffs, broadcast circulars, and manage community user roles.
                </p>
              </div>
            </div>
          </div>
        )}
      </Modal>
    </div>
  );
}
