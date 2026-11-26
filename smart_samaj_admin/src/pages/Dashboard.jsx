import React, { useState, useEffect } from 'react';
import api from '../services/api';
import {
  CalendarCheck,
  Clock,
  CheckCircle,
  IndianRupee,
  Users,
  Building,
  AlertCircle,
  ArrowRight,
  Eye,
  Check,
  X,
  CalendarDays,
  CreditCard,
  ExternalLink
} from 'lucide-react';
import Modal from '../components/Modal';

export default function Dashboard({ navigateTo }) {
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [selectedBooking, setSelectedBooking] = useState(null);
  const [actionLoading, setActionLoading] = useState(false);

  const fetchDashboardData = async () => {
    try {
      setLoading(true);
      const res = await api.get('/admin/dashboard');
      if (res.data?.success) {
        setData(res.data.data);
      }
    } catch (err) {
      console.error('Failed to load dashboard data:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchDashboardData();
  }, []);

  const handleApprove = async (bookingId) => {
    try {
      setActionLoading(true);
      await api.put(`/admin/bookings/${bookingId}/approve`);
      setSelectedBooking(null);
      fetchDashboardData();
    } catch (err) {
      alert(err.response?.data?.message || 'Failed to approve booking.');
    } finally {
      setActionLoading(false);
    }
  };

  const handleReject = async (bookingId) => {
    const reason = prompt('Enter rejection reason:') || 'Slot unavailable';
    try {
      setActionLoading(true);
      await api.put(`/admin/bookings/${bookingId}/reject`, { reason });
      setSelectedBooking(null);
      fetchDashboardData();
    } catch (err) {
      alert(err.response?.data?.message || 'Failed to reject booking.');
    } finally {
      setActionLoading(false);
    }
  };

  const summary = data?.summary || {
    total_bookings: 0,
    pending_bookings: 0,
    confirmed_bookings: 0,
    pending_payments: 0,
    total_revenue: 0,
    total_users: 0,
    total_halls: 0
  };

  const recent = data?.recent_bookings || [];

  return (
    <div>
      {/* Alert Banner for pending tasks */}
      {(summary.pending_bookings > 0 || summary.pending_payments > 0) && (
        <div style={{
          backgroundColor: '#fffbeb',
          border: '1.5px solid #fef3c7',
          borderRadius: '14px',
          padding: '18px 24px',
          marginBottom: '26px',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          flexWrap: 'wrap',
          gap: '14px',
          boxShadow: 'var(--shadow-sm)'
        }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '14px' }}>
            <div style={{ background: '#fef3c7', padding: '10px', borderRadius: '10px' }}>
              <AlertCircle size={24} color="#d97706" />
            </div>
            <div>
              <strong style={{ color: '#92400e', fontSize: '1rem', display: 'block' }}>
                Pending Review Required:
              </strong>
              <span style={{ color: '#b45309', fontSize: '0.9rem' }}>
                You have <strong>{summary.pending_bookings}</strong> booking requests pending approval and <strong>{summary.pending_payments}</strong> payment receipts awaiting verification.
              </span>
            </div>
          </div>
          <div style={{ display: 'flex', gap: '10px' }}>
            {summary.pending_bookings > 0 && (
              <button
                onClick={() => navigateTo('bookings', { tab: 'pending' })}
                className="btn btn-sm btn-primary"
                style={{ backgroundColor: '#d97706', borderColor: '#d97706' }}
              >
                Review Bookings ({summary.pending_bookings})
                <ArrowRight size={14} />
              </button>
            )}
            {summary.pending_payments > 0 && (
              <button
                onClick={() => navigateTo('payments', { status: 'pending' })}
                className="btn btn-sm btn-secondary"
                style={{ color: '#b45309', borderColor: '#fde68a' }}
              >
                Review Payments ({summary.pending_payments})
                <ArrowRight size={14} />
              </button>
            )}
          </div>
        </div>
      )}

      {/* Metrics Stat Grid with Interactive Links */}
      <div className="stats-grid">
        <div
          className="stat-card"
          onClick={() => navigateTo('bookings', { tab: 'all' })}
          style={{ cursor: 'pointer' }}
          title="Click to view all hall bookings"
        >
          <div>
            <div className="stat-label">Total Bookings</div>
            <div className="stat-value">{summary.total_bookings}</div>
            <div style={{ fontSize: '0.75rem', color: '#2563eb', marginTop: '6px', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '4px' }}>
              <span>View Bookings</span>
              <ArrowRight size={12} />
            </div>
          </div>
          <div className="stat-icon icon-blue">
            <CalendarCheck size={24} />
          </div>
        </div>

        <div
          className="stat-card"
          onClick={() => navigateTo('bookings', { tab: 'pending' })}
          style={{ cursor: 'pointer' }}
          title="Click to view pending booking requests"
        >
          <div>
            <div className="stat-label">Pending Approval</div>
            <div className="stat-value" style={{ color: '#d97706' }}>{summary.pending_bookings}</div>
            <div style={{ fontSize: '0.75rem', color: '#d97706', marginTop: '6px', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '4px' }}>
              <span>Requires action</span>
              <ArrowRight size={12} />
            </div>
          </div>
          <div className="stat-icon icon-amber">
            <Clock size={24} />
          </div>
        </div>

        <div
          className="stat-card"
          onClick={() => navigateTo('bookings', { tab: 'confirmed' })}
          style={{ cursor: 'pointer' }}
          title="Click to view confirmed bookings"
        >
          <div>
            <div className="stat-label">Confirmed Bookings</div>
            <div className="stat-value" style={{ color: '#16a34a' }}>{summary.confirmed_bookings}</div>
            <div style={{ fontSize: '0.75rem', color: '#16a34a', marginTop: '6px', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '4px' }}>
              <span>Scheduled events</span>
              <ArrowRight size={12} />
            </div>
          </div>
          <div className="stat-icon icon-green">
            <CheckCircle size={24} />
          </div>
        </div>

        <div
          className="stat-card"
          onClick={() => navigateTo('reports')}
          style={{ cursor: 'pointer' }}
          title="Click to view financial statements"
        >
          <div>
            <div className="stat-label">Total Realized Revenue</div>
            <div className="stat-value">₹{Number(summary.total_revenue).toLocaleString('en-IN')}</div>
            <div style={{ fontSize: '0.75rem', color: '#0891b2', marginTop: '6px', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '4px' }}>
              <span>Financial Reports</span>
              <ArrowRight size={12} />
            </div>
          </div>
          <div className="stat-icon icon-cyan">
            <IndianRupee size={24} />
          </div>
        </div>

        <div
          className="stat-card"
          onClick={() => navigateTo('members')}
          style={{ cursor: 'pointer' }}
          title="Click to view community members directory"
        >
          <div>
            <div className="stat-label">Community Members</div>
            <div className="stat-value">{summary.total_users}</div>
            <div style={{ fontSize: '0.75rem', color: '#2563eb', marginTop: '6px', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '4px' }}>
              <span>Member Directory</span>
              <ArrowRight size={12} />
            </div>
          </div>
          <div className="stat-icon icon-blue">
            <Users size={24} />
          </div>
        </div>

        <div
          className="stat-card"
          onClick={() => navigateTo('sections')}
          style={{ cursor: 'pointer' }}
          title="Click to manage facilities & tariffs"
        >
          <div>
            <div className="stat-label">Hall Facilities</div>
            <div className="stat-value">{summary.total_halls || 3}</div>
            <div style={{ fontSize: '0.75rem', color: '#16a34a', marginTop: '6px', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '4px' }}>
              <span>Tariffs & Sections</span>
              <ArrowRight size={12} />
            </div>
          </div>
          <div className="stat-icon icon-green">
            <Building size={24} />
          </div>
        </div>
      </div>

      {/* Quick Navigation Action Tiles */}
      <div style={{
        display: 'grid',
        gridTemplateColumns: 'repeat(auto-fit, minmax(280px, 1fr))',
        gap: '16px',
        marginBottom: '28px'
      }}>
        <div
          onClick={() => navigateTo('calendar')}
          style={{
            background: 'white',
            border: '1px solid #e2e8f0',
            borderRadius: '12px',
            padding: '16px 20px',
            cursor: 'pointer',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            boxShadow: 'var(--shadow-sm)',
            transition: 'all 0.15s ease'
          }}
          onMouseEnter={(e) => { e.currentTarget.style.borderColor = '#2563eb'; e.currentTarget.style.transform = 'translateY(-2px)'; }}
          onMouseLeave={(e) => { e.currentTarget.style.borderColor = '#e2e8f0'; e.currentTarget.style.transform = 'none'; }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '14px' }}>
            <div style={{ background: '#eff6ff', color: '#2563eb', padding: '10px', borderRadius: '10px' }}>
              <CalendarDays size={22} />
            </div>
            <div>
              <div style={{ fontWeight: 700, color: '#0f172a' }}>Hall Occupancy Calendar</div>
              <div style={{ fontSize: '0.8rem', color: '#64748b' }}>Check monthly availability & schedule</div>
            </div>
          </div>
          <ArrowRight size={18} color="#94a3b8" />
        </div>

        <div
          onClick={() => navigateTo('payments')}
          style={{
            background: 'white',
            border: '1px solid #e2e8f0',
            borderRadius: '12px',
            padding: '16px 20px',
            cursor: 'pointer',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            boxShadow: 'var(--shadow-sm)',
            transition: 'all 0.15s ease'
          }}
          onMouseEnter={(e) => { e.currentTarget.style.borderColor = '#16a34a'; e.currentTarget.style.transform = 'translateY(-2px)'; }}
          onMouseLeave={(e) => { e.currentTarget.style.borderColor = '#e2e8f0'; e.currentTarget.style.transform = 'none'; }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '14px' }}>
            <div style={{ background: '#f0fdf4', color: '#16a34a', padding: '10px', borderRadius: '10px' }}>
              <CreditCard size={22} />
            </div>
            <div>
              <div style={{ fontWeight: 700, color: '#0f172a' }}>Payment Verifications</div>
              <div style={{ fontSize: '0.8rem', color: '#64748b' }}>Review UPI receipts & advance tokens</div>
            </div>
          </div>
          <ArrowRight size={18} color="#94a3b8" />
        </div>
      </div>

      {/* Recent Bookings Table */}
      <div className="table-card">
        <div className="table-header">
          <div>
            <h2 className="table-title">Recent Hall Booking Requests</h2>
            <p style={{ color: '#64748b', fontSize: '0.85rem', marginTop: '2px' }}>
              Latest community event and hall reservations
            </p>
          </div>
          <button onClick={() => navigateTo('bookings', { tab: 'all' })} className="btn btn-secondary btn-sm">
            View All Bookings
            <ArrowRight size={14} />
          </button>
        </div>

        <div className="table-responsive">
          <table className="data-table">
            <thead>
              <tr>
                <th>Booking #</th>
                <th>Member Details</th>
                <th>Hall Section</th>
                <th>Event Date</th>
                <th>Time Slot</th>
                <th>Amount</th>
                <th>Status</th>
                <th>Action</th>
              </tr>
            </thead>
            <tbody>
              {recent.length === 0 ? (
                <tr>
                  <td colSpan={8} style={{ textAlign: 'center', padding: '36px', color: '#64748b' }}>
                    {loading ? 'Loading dashboard data...' : 'No recent bookings recorded.'}
                  </td>
                </tr>
              ) : (
                recent.map((b) => (
                  <tr key={b.id}>
                    <td>
                      <span style={{ fontWeight: 700, color: '#2563eb' }}>
                        {b.booking_number || `#BK-${b.id}`}
                      </span>
                    </td>
                    <td>
                      <div style={{ fontWeight: 600 }}>{b.user_name || 'Member'}</div>
                      <div style={{ fontSize: '0.78rem', color: '#64748b' }}>{b.mobile_number || '-'}</div>
                    </td>
                    <td>{b.section_name || 'Main Hall'}</td>
                    <td>{b.booking_date}</td>
                    <td>
                      <span style={{ textTransform: 'capitalize' }}>{b.time_slot || 'Full Day'}</span>
                    </td>
                    <td>
                      <strong style={{ color: '#0f172a' }}>₹{Number(b.total_amount).toLocaleString('en-IN')}</strong>
                    </td>
                    <td>
                      <span className={`badge badge-${b.status}`}>
                        {b.status}
                      </span>
                    </td>
                    <td>
                      <button
                        onClick={() => setSelectedBooking(b)}
                        className="btn btn-secondary btn-sm"
                        style={{ padding: '4px 10px' }}
                      >
                        <Eye size={14} />
                        <span>Details</span>
                      </button>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>

      {/* Booking Quick Detail Modal */}
      {selectedBooking && (
        <Modal
          isOpen={!!selectedBooking}
          onClose={() => setSelectedBooking(null)}
          title={`Booking ${selectedBooking.booking_number || selectedBooking.id}`}
          footer={
            <>
              {selectedBooking.status === 'pending' && (
                <>
                  <button
                    disabled={actionLoading}
                    onClick={() => handleReject(selectedBooking.id)}
                    className="btn btn-danger btn-sm"
                  >
                    <X size={15} />
                    Reject
                  </button>
                  <button
                    disabled={actionLoading}
                    onClick={() => handleApprove(selectedBooking.id)}
                    className="btn btn-success btn-sm"
                  >
                    <Check size={15} />
                    Approve Booking
                  </button>
                </>
              )}
              <button onClick={() => setSelectedBooking(null)} className="btn btn-secondary btn-sm">
                Close
              </button>
            </>
          }
        >
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '16px', fontSize: '0.9rem' }}>
            <div>
              <div className="stat-label">Applicant Name</div>
              <div style={{ fontWeight: 600 }}>{selectedBooking.user_name || 'Member'}</div>
            </div>
            <div>
              <div className="stat-label">Mobile Number</div>
              <div style={{ fontWeight: 600 }}>{selectedBooking.mobile_number}</div>
            </div>
            <div>
              <div className="stat-label">Hall Section</div>
              <div style={{ fontWeight: 600 }}>{selectedBooking.section_name || 'Main Auditorium'}</div>
            </div>
            <div>
              <div className="stat-label">Booking Date</div>
              <div style={{ fontWeight: 600 }}>{selectedBooking.booking_date}</div>
            </div>
            <div>
              <div className="stat-label">Time Slot</div>
              <div style={{ fontWeight: 600, textTransform: 'capitalize' }}>{selectedBooking.time_slot}</div>
            </div>
            <div>
              <div className="stat-label">Current Status</div>
              <span className={`badge badge-${selectedBooking.status}`}>{selectedBooking.status}</span>
            </div>
            <div>
              <div className="stat-label">Total Amount</div>
              <div style={{ fontSize: '1.2rem', fontWeight: 800, color: '#0f172a' }}>
                ₹{Number(selectedBooking.total_amount).toLocaleString('en-IN')}
              </div>
            </div>
            <div>
              <div className="stat-label">Advance Required</div>
              <div style={{ fontSize: '1.1rem', fontWeight: 700, color: '#16a34a' }}>
                ₹{Number(selectedBooking.advance_amount || 0).toLocaleString('en-IN')}
              </div>
            </div>
          </div>
        </Modal>
      )}
    </div>
  );
}
