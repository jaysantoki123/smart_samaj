import React, { useState, useEffect } from 'react';
import api from '../services/api';
import {
  Search,
  Filter,
  Eye,
  Check,
  X,
  RefreshCw,
  Download,
  Printer,
  ShieldCheck,
  Calendar,
  FileCheck2
} from 'lucide-react';
import Modal from '../components/Modal';
import Pagination from '../components/Pagination';

const STATUS_TABS = ['all', 'pending', 'approved', 'confirmed', 'cancelled', 'rejected'];

export default function Bookings({ initialTab = 'all', navigateTo }) {
  const [bookings, setBookings] = useState([]);
  const [loading, setLoading] = useState(true);
  const [activeTab, setActiveTab] = useState(initialTab);
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedBooking, setSelectedBooking] = useState(null);
  const [printBooking, setPrintBooking] = useState(null);
  const [actionLoading, setActionLoading] = useState(false);
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(10);

  useEffect(() => {
    setActiveTab(initialTab);
    setPage(1);
  }, [initialTab]);

  const fetchBookings = async () => {
    try {
      setLoading(true);
      const params = {};
      if (activeTab !== 'all') params.status = activeTab;
      if (searchTerm) params.search = searchTerm;

      const res = await api.get('/admin/bookings', { params });
      if (res.data?.success) {
        // Robust handling whether res.data.data is directly the array or an object
        const list = Array.isArray(res.data.data) ? res.data.data : (res.data.data?.bookings || []);
        setBookings(list);
      }
    } catch (err) {
      console.error('Failed to fetch bookings:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    setPage(1);
    fetchBookings();
  }, [activeTab]);

  const handleSearch = (e) => {
    e.preventDefault();
    setPage(1);
    fetchBookings();
  };

  const handleApprove = async (id) => {
    if (!window.confirm('Are you sure you want to approve this booking request?')) return;
    try {
      setActionLoading(true);
      await api.put(`/admin/bookings/${id}/approve`);
      setSelectedBooking(null);
      fetchBookings();
    } catch (err) {
      alert(err.response?.data?.message || 'Approval failed.');
    } finally {
      setActionLoading(false);
    }
  };

  const handleReject = async (id) => {
    const reason = prompt('Please enter rejection reason:', 'Date/Slot unavailable') || '';
    if (!reason) return;
    try {
      setActionLoading(true);
      await api.put(`/admin/bookings/${id}/reject`, { reason });
      setSelectedBooking(null);
      fetchBookings();
    } catch (err) {
      alert(err.response?.data?.message || 'Rejection failed.');
    } finally {
      setActionLoading(false);
    }
  };

  // CSV Export feature
  const exportToCSV = () => {
    if (bookings.length === 0) {
      alert('No booking records to export.');
      return;
    }

    const headers = ['Booking Number', 'Member Name', 'Mobile Number', 'Hall Section', 'Event Type', 'Booking Date', 'Time Slot', 'Total Amount', 'Advance Amount', 'Status'];
    const rows = bookings.map(b => [
      `"${b.booking_number || b.id}"`,
      `"${b.user_name || b.user?.name || 'Member'}"`,
      `"${b.mobile_number || b.user?.mobile_number || ''}"`,
      `"${b.section_name || b.section?.name || ''}"`,
      `"${b.event_type_name || b.eventType?.name || b.event_name || ''}"`,
      `"${b.booking_date}"`,
      `"${b.time_slot || 'Full Day'}"`,
      b.total_amount,
      b.advance_amount || 0,
      `"${b.status}"`
    ]);

    const csvContent = 'data:text/csv;charset=utf-8,' + [headers.join(','), ...rows.map(e => e.join(','))].join('\n');
    const encodedUri = encodeURI(csvContent);
    const link = document.createElement('a');
    link.setAttribute('href', encodedUri);
    link.setAttribute('download', `smart_samaj_bookings_${activeTab}_${new Date().toISOString().slice(0, 10)}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  const paginatedBookings = bookings.slice((page - 1) * pageSize, page * pageSize);

  return (
    <div>
      <div className="table-card">
        {/* Status Filter Tabs */}
        <div className="tabs-container">
          {STATUS_TABS.map((tab) => (
            <button
              key={tab}
              onClick={() => setActiveTab(tab)}
              className={`tab-btn ${activeTab === tab ? 'active' : ''}`}
            >
              {tab.charAt(0).toUpperCase() + tab.slice(1)}
            </button>
          ))}
        </div>

        {/* Search & Actions Bar */}
        <div className="table-header">
          <form onSubmit={handleSearch} style={{ display: 'flex', gap: '12px', flex: 1, maxWidth: '420px' }}>
            <div style={{ position: 'relative', width: '100%' }}>
              <input
                type="text"
                className="form-input"
                style={{ paddingLeft: '38px', height: '40px' }}
                placeholder="Search by Booking #, Member name..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
              />
              <Search size={18} style={{ position: 'absolute', left: '12px', top: '11px', color: '#94a3b8' }} />
            </div>
            <button type="submit" className="btn btn-secondary btn-sm">
              Search
            </button>
          </form>

          <div style={{ display: 'flex', gap: '8px' }}>
            <button onClick={exportToCSV} className="btn btn-secondary btn-sm" title="Export CSV file">
              <Download size={15} />
              Export CSV
            </button>
            <button onClick={fetchBookings} className="btn btn-secondary btn-sm">
              <RefreshCw size={15} />
            </button>
          </div>
        </div>

        {/* Bookings Table */}
        <div className="table-responsive">
          <table className="data-table">
            <thead>
              <tr>
                <th>Booking Ref</th>
                <th>Member / Mobile</th>
                <th>Hall Section</th>
                <th>Event Date</th>
                <th>Time Slot</th>
                <th>Total (₹)</th>
                <th>Status</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {bookings.length === 0 ? (
                <tr>
                  <td colSpan={8} style={{ textAlign: 'center', padding: '48px', color: '#64748b' }}>
                    {loading ? 'Fetching bookings from server...' : `No ${activeTab !== 'all' ? activeTab : ''} bookings matching current criteria.`}
                  </td>
                </tr>
              ) : (
                paginatedBookings.map((b) => (
                  <tr key={b.id}>
                    <td>
                      <span style={{ fontWeight: 700, color: '#2563eb' }}>
                        {b.booking_number || `#BK-${b.id}`}
                      </span>
                    </td>
                    <td>
                      <div style={{ fontWeight: 600 }}>{b.user_name || b.user?.name || 'Member'}</div>
                      <div style={{ fontSize: '0.78rem', color: '#64748b' }}>
                        {b.mobile_number || b.user?.mobile_number || '-'}
                      </div>
                    </td>
                    <td>{b.section_name || b.section?.name || 'Main Hall'}</td>
                    <td>{b.booking_date}</td>
                    <td>
                      <span style={{ textTransform: 'capitalize' }}>{b.time_slot || 'Full Day'}</span>
                    </td>
                    <td>
                      <strong>₹{Number(b.total_amount).toLocaleString('en-IN')}</strong>
                    </td>
                    <td>
                      <span className={`badge badge-${b.status}`}>
                        {b.status}
                      </span>
                    </td>
                    <td>
                      <div style={{ display: 'flex', gap: '6px' }}>
                        <button
                          onClick={() => setSelectedBooking(b)}
                          className="btn btn-secondary btn-sm"
                          title="View Details"
                        >
                          <Eye size={14} />
                        </button>
                        <button
                          onClick={() => setPrintBooking(b)}
                          className="btn btn-secondary btn-sm"
                          title="Print Official Permit"
                        >
                          <Printer size={14} />
                        </button>
                        {b.status === 'pending' && (
                          <>
                            <button
                              onClick={() => handleApprove(b.id)}
                              className="btn btn-success btn-sm"
                              title="Approve Booking"
                            >
                              <Check size={14} />
                            </button>
                            <button
                              onClick={() => handleReject(b.id)}
                              className="btn btn-danger btn-sm"
                              title="Reject Booking"
                            >
                              <X size={14} />
                            </button>
                          </>
                        )}
                      </div>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>

        <Pagination
          currentPage={page}
          totalItems={bookings.length}
          pageSize={pageSize}
          onPageChange={setPage}
          onPageSizeChange={setPageSize}
          pageSizeOptions={[5, 10, 20, 50]}
        />
      </div>

      {/* Booking Details Modal */}
      {selectedBooking && (
        <Modal
          isOpen={!!selectedBooking}
          onClose={() => setSelectedBooking(null)}
          title={`Booking Details: ${selectedBooking.booking_number || selectedBooking.id}`}
          footer={
            <>
              <button
                onClick={() => {
                  const b = selectedBooking;
                  setSelectedBooking(null);
                  setPrintBooking(b);
                }}
                className="btn btn-secondary btn-sm"
              >
                <Printer size={14} />
                Print Permit
              </button>
              {selectedBooking.status === 'pending' && (
                <>
                  <button
                    disabled={actionLoading}
                    onClick={() => handleReject(selectedBooking.id)}
                    className="btn btn-danger btn-sm"
                  >
                    Reject
                  </button>
                  <button
                    disabled={actionLoading}
                    onClick={() => handleApprove(selectedBooking.id)}
                    className="btn btn-success btn-sm"
                  >
                    Approve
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
              <div className="stat-label">Member Name</div>
              <div style={{ fontWeight: 600 }}>{selectedBooking.user_name || selectedBooking.user?.name || 'Member'}</div>
            </div>
            <div>
              <div className="stat-label">Mobile Number</div>
              <div style={{ fontWeight: 600 }}>{selectedBooking.mobile_number || selectedBooking.user?.mobile_number}</div>
            </div>
            <div>
              <div className="stat-label">Hall Section</div>
              <div style={{ fontWeight: 600 }}>{selectedBooking.section_name || selectedBooking.section?.name}</div>
            </div>
            <div>
              <div className="stat-label">Event Date</div>
              <div style={{ fontWeight: 600 }}>{selectedBooking.booking_date}</div>
            </div>
            <div>
              <div className="stat-label">Time Slot</div>
              <div style={{ fontWeight: 600, textTransform: 'capitalize' }}>{selectedBooking.time_slot}</div>
            </div>
            <div>
              <div className="stat-label">Guest Count</div>
              <div style={{ fontWeight: 600 }}>{selectedBooking.guest_count || 'N/A'} Guests</div>
            </div>
            <div>
              <div className="stat-label">Air Conditioning (AC)</div>
              <div style={{ fontWeight: 600 }}>{selectedBooking.is_ac ? 'Yes (AC)' : 'Non-AC'}</div>
            </div>
            <div>
              <div className="stat-label">Status</div>
              <span className={`badge badge-${selectedBooking.status}`}>{selectedBooking.status}</span>
            </div>
            <div style={{ gridColumn: 'span 2', padding: '12px', background: '#f8fafc', borderRadius: '8px' }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '6px' }}>
                <span style={{ color: '#64748b' }}>Total Tariff:</span>
                <strong>₹{Number(selectedBooking.total_amount).toLocaleString('en-IN')}</strong>
              </div>
              <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '6px' }}>
                <span style={{ color: '#64748b' }}>Advance Due (50%):</span>
                <strong style={{ color: '#16a34a' }}>₹{Number(selectedBooking.advance_amount || 0).toLocaleString('en-IN')}</strong>
              </div>
              {selectedBooking.special_note && (
                <div style={{ marginTop: '10px', paddingTop: '10px', borderTop: '1px solid #e2e8f0', fontSize: '0.85rem' }}>
                  <span style={{ color: '#64748b' }}>Special Note: </span>
                  <em>{selectedBooking.special_note}</em>
                </div>
              )}
            </div>
          </div>
        </Modal>
      )}

      {/* Printable Official Booking Voucher Modal */}
      {printBooking && (
        <Modal
          isOpen={!!printBooking}
          onClose={() => setPrintBooking(null)}
          title="Official Hall Reservation Permit"
          footer={
            <>
              <button
                onClick={() => window.print()}
                className="btn btn-primary btn-sm"
              >
                <Printer size={15} />
                Print Voucher
              </button>
              <button onClick={() => setPrintBooking(null)} className="btn btn-secondary btn-sm">
                Close
              </button>
            </>
          }
        >
          <div id="print-area" style={{ padding: '16px', border: '2px solid #0f172a', borderRadius: '8px', background: 'white' }}>
            <div style={{ textAlign: 'center', borderBottom: '2px solid #0f172a', paddingBottom: '12px', marginBottom: '16px' }}>
              <h2 style={{ fontSize: '1.25rem', fontWeight: 800, color: '#0f172a', letterSpacing: '-0.02em' }}>
                SHREE KADVA PATIDAR SAMAJ TRUST
              </h2>
              <p style={{ fontSize: '0.8rem', color: '#475569' }}>
                Samaj Bhavan, Ring Road, Rajkot | Office Helpline: +91 99999 99999
              </p>
              <div style={{
                display: 'inline-block',
                marginTop: '8px',
                padding: '4px 14px',
                backgroundColor: '#0f172a',
                color: 'white',
                fontSize: '0.8rem',
                fontWeight: 700,
                borderRadius: '4px',
                textTransform: 'uppercase'
              }}>
                Hall Booking Confirmation Voucher
              </div>
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '12px', fontSize: '0.88rem', marginBottom: '16px' }}>
              <div>
                <span style={{ color: '#64748b', fontSize: '0.78rem' }}>PERMIT NUMBER</span>
                <div style={{ fontWeight: 800, fontSize: '1rem', color: '#2563eb' }}>
                  {printBooking.booking_number || `#BK-${printBooking.id}`}
                </div>
              </div>
              <div>
                <span style={{ color: '#64748b', fontSize: '0.78rem' }}>RESERVATION DATE</span>
                <div style={{ fontWeight: 700 }}>{printBooking.booking_date}</div>
              </div>
              <div>
                <span style={{ color: '#64748b', fontSize: '0.78rem' }}>APPLICANT MEMBER</span>
                <div style={{ fontWeight: 700 }}>{printBooking.user_name || printBooking.user?.name || 'Member'}</div>
              </div>
              <div>
                <span style={{ color: '#64748b', fontSize: '0.78rem' }}>CONTACT MOBILE</span>
                <div style={{ fontWeight: 700 }}>{printBooking.mobile_number || printBooking.user?.mobile_number}</div>
              </div>
              <div>
                <span style={{ color: '#64748b', fontSize: '0.78rem' }}>VENUE / SECTION</span>
                <div style={{ fontWeight: 700 }}>{printBooking.section_name || printBooking.section?.name}</div>
              </div>
              <div>
                <span style={{ color: '#64748b', fontSize: '0.78rem' }}>TIME SLOT & AC</span>
                <div style={{ fontWeight: 700, textTransform: 'capitalize' }}>
                  {printBooking.time_slot} | {printBooking.is_ac ? 'AC Active' : 'Non-AC'}
                </div>
              </div>
            </div>

            <div style={{ background: '#f8fafc', border: '1px solid #cbd5e1', borderRadius: '6px', padding: '12px', marginBottom: '16px' }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.9rem', marginBottom: '6px' }}>
                <span>Total Hall Tariff:</span>
                <strong>₹{Number(printBooking.total_amount).toLocaleString('en-IN')}</strong>
              </div>
              <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.9rem' }}>
                <span>Status of Booking:</span>
                <strong style={{ textTransform: 'uppercase', color: printBooking.status === 'confirmed' ? '#16a34a' : '#d97706' }}>
                  {printBooking.status}
                </strong>
              </div>
            </div>

            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-end', paddingTop: '20px', borderTop: '1px dashed #cbd5e1' }}>
              <div style={{ fontSize: '0.75rem', color: '#64748b' }}>
                Issued by Samaj Booking Office<br />
                Computer Generated Verification Slip
              </div>
              <div style={{ textAlign: 'center' }}>
                <div style={{ width: '120px', borderBottom: '1px solid #0f172a', marginBottom: '4px' }}></div>
                <span style={{ fontSize: '0.72rem', fontWeight: 700 }}>Authorized Signatory</span>
              </div>
            </div>
          </div>
        </Modal>
      )}
    </div>
  );
}
