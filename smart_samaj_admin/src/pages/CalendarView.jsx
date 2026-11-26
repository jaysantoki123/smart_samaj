import React, { useState, useEffect } from 'react';
import api from '../services/api';
import {
  Calendar as CalendarIcon,
  ChevronLeft,
  ChevronRight,
  CheckCircle2,
  AlertCircle,
  RefreshCw,
  Clock,
  Building,
  User,
  CalendarDays
} from 'lucide-react';
import Modal from '../components/Modal';

export default function CalendarView() {
  const today = new Date();
  const [currentYear, setCurrentYear] = useState(today.getFullYear());
  const [currentMonth, setCurrentMonth] = useState(today.getMonth() + 1);
  const [calendarData, setCalendarData] = useState([]);
  const [loading, setLoading] = useState(true);
  const [selectedDay, setSelectedDay] = useState(null);
  const [dayDetails, setDayDetails] = useState(null);
  const [dayLoading, setDayLoading] = useState(false);
  const [activeFilter, setActiveFilter] = useState('all'); // 'all', 'available', 'partially_booked', 'fully_booked'

  const monthString = `${currentYear}-${String(currentMonth).padStart(2, '0')}`;

  const fetchCalendar = async () => {
    try {
      setLoading(true);
      const res = await api.get(`/calendar?month=${monthString}&hall_id=1`);
      if (res.data?.success) {
        // Robust handling: res.data.data is directly the array of days
        const days = Array.isArray(res.data.data) ? res.data.data : (res.data.data?.days || []);
        setCalendarData(days);
      }
    } catch (err) {
      console.error('Failed to load calendar:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchCalendar();
  }, [currentYear, currentMonth]);

  const handlePrevMonth = () => {
    if (currentMonth === 1) {
      setCurrentMonth(12);
      setCurrentYear(prev => prev - 1);
    } else {
      setCurrentMonth(prev => prev - 1);
    }
  };

  const handleNextMonth = () => {
    if (currentMonth === 12) {
      setCurrentMonth(1);
      setCurrentYear(prev => prev + 1);
    } else {
      setCurrentMonth(prev => prev + 1);
    }
  };

  const handleToday = () => {
    setCurrentYear(today.getFullYear());
    setCurrentMonth(today.getMonth() + 1);
  };

  const handleSelectDay = async (day) => {
    setSelectedDay(day);
    setDayLoading(true);
    try {
      const res = await api.get(`/calendar/date/${day.date}?hall_id=1`);
      if (res.data?.success) {
        setDayDetails(res.data.data);
      }
    } catch (err) {
      console.error('Failed to load date details:', err);
    } finally {
      setDayLoading(false);
    }
  };

  const monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  // Calculate day-of-week for 1st day of current month (0 = Sun, 1 = Mon, ..., 6 = Sat)
  const firstDayOfWeek = new Date(currentYear, currentMonth - 1, 1).getDay();

  // Create padding for leading blank cells
  const leadingBlanks = Array.from({ length: firstDayOfWeek });

  const todayStr = `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, '0')}-${String(today.getDate()).padStart(2, '0')}`;

  // Counts by status category
  const availableDaysCount = calendarData.filter(d =>
    !(d.status === 'fully_booked' || (d.total_sections > 0 && d.available_sections === 0)) &&
    !(d.status === 'partially_booked' || (d.booked_sections > 0 && d.available_sections > 0))
  ).length;

  const partialDaysCount = calendarData.filter(d =>
    (d.status === 'partially_booked' || (d.booked_sections > 0 && d.available_sections > 0)) &&
    !(d.status === 'fully_booked' || (d.total_sections > 0 && d.available_sections === 0))
  ).length;

  const fullyBookedDaysCount = calendarData.filter(d =>
    d.status === 'fully_booked' || (d.total_sections > 0 && d.available_sections === 0)
  ).length;

  return (
    <div>
      <div className="table-card">
        {/* Navigation & Month Header */}
        <div className="table-header" style={{ padding: '20px 28px' }}>
          <div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <CalendarDays size={22} color="#2563eb" />
              <h2 className="table-title">Hall Occupancy & Booking Calendar</h2>
            </div>
            <p style={{ color: '#64748b', fontSize: '0.85rem', marginTop: '2px' }}>
              Real-time schedule of AC auditoriums, dining halls, and availability matrix
            </p>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
            <button
              onClick={handleToday}
              className="btn btn-secondary btn-sm"
              style={{ fontWeight: 600 }}
            >
              Today
            </button>

            <div style={{
              display: 'flex',
              alignItems: 'center',
              gap: '6px',
              background: '#f1f5f9',
              borderRadius: '10px',
              padding: '4px 6px',
              border: '1px solid #e2e8f0'
            }}>
              <button
                onClick={handlePrevMonth}
                className="btn btn-secondary btn-sm"
                style={{ padding: '6px 10px', border: 'none', background: 'white' }}
                title="Previous Month"
              >
                <ChevronLeft size={16} />
              </button>
              <strong style={{ minWidth: '150px', textAlign: 'center', fontSize: '0.98rem', color: '#0f172a' }}>
                {monthNames[currentMonth - 1]} {currentYear}
              </strong>
              <button
                onClick={handleNextMonth}
                className="btn btn-secondary btn-sm"
                style={{ padding: '6px 10px', border: 'none', background: 'white' }}
                title="Next Month"
              >
                <ChevronRight size={16} />
              </button>
            </div>

            <button
              onClick={fetchCalendar}
              disabled={loading}
              className="btn btn-secondary btn-sm"
              title="Refresh Calendar"
            >
              <RefreshCw size={15} className={loading ? 'spin' : ''} />
            </button>
          </div>
        </div>

        {/* Interactive Filter Bar */}
        <div style={{
          display: 'flex',
          gap: '12px',
          padding: '14px 28px',
          background: '#f8fafc',
          borderBottom: '1px solid #e2e8f0',
          fontSize: '0.84rem',
          flexWrap: 'wrap',
          alignItems: 'center'
        }}>
          <button
            onClick={() => setActiveFilter(prev => prev === 'available' ? 'all' : 'available')}
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              gap: '8px',
              padding: '6px 14px',
              borderRadius: '9999px',
              fontSize: '0.82rem',
              fontWeight: 600,
              cursor: 'pointer',
              border: activeFilter === 'available' ? '2px solid #16a34a' : '1px solid #bbf7d0',
              background: activeFilter === 'available' ? '#dcfce7' : 'white',
              color: '#166534',
              transition: 'all 0.15s ease',
              boxShadow: activeFilter === 'available' ? '0 0 0 2px rgba(34, 197, 94, 0.25)' : 'none'
            }}
            title="Click to toggle Completely Available filter"
          >
            <span style={{
              width: '12px',
              height: '12px',
              borderRadius: '3px',
              background: activeFilter === 'available' ? '#16a34a' : '#dcfce7',
              border: '2px solid #22c55e'
            }}></span>
            <span>Completely Available ({availableDaysCount})</span>
          </button>

          <button
            onClick={() => setActiveFilter(prev => prev === 'partially_booked' ? 'all' : 'partially_booked')}
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              gap: '8px',
              padding: '6px 14px',
              borderRadius: '9999px',
              fontSize: '0.82rem',
              fontWeight: 600,
              cursor: 'pointer',
              border: activeFilter === 'partially_booked' ? '2px solid #d97706' : '1px solid #fde68a',
              background: activeFilter === 'partially_booked' ? '#fef3c7' : 'white',
              color: '#854d0e',
              transition: 'all 0.15s ease',
              boxShadow: activeFilter === 'partially_booked' ? '0 0 0 2px rgba(217, 119, 6, 0.25)' : 'none'
            }}
            title="Click to toggle Partially Booked filter"
          >
            <span style={{
              width: '12px',
              height: '12px',
              borderRadius: '3px',
              background: activeFilter === 'partially_booked' ? '#d97706' : '#fef3c7',
              border: '2px solid #eab308'
            }}></span>
            <span>Partially Booked ({partialDaysCount})</span>
          </button>

          <button
            onClick={() => setActiveFilter(prev => prev === 'fully_booked' ? 'all' : 'fully_booked')}
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              gap: '8px',
              padding: '6px 14px',
              borderRadius: '9999px',
              fontSize: '0.82rem',
              fontWeight: 600,
              cursor: 'pointer',
              border: activeFilter === 'fully_booked' ? '2px solid #dc2626' : '1px solid #fecaca',
              background: activeFilter === 'fully_booked' ? '#fee2e2' : 'white',
              color: '#991b1b',
              transition: 'all 0.15s ease',
              boxShadow: activeFilter === 'fully_booked' ? '0 0 0 2px rgba(220, 38, 38, 0.25)' : 'none'
            }}
            title="Click to toggle Fully Booked filter"
          >
            <span style={{
              width: '12px',
              height: '12px',
              borderRadius: '3px',
              background: activeFilter === 'fully_booked' ? '#dc2626' : '#fee2e2',
              border: '2px solid #ef4444'
            }}></span>
            <span>Fully Booked ({fullyBookedDaysCount})</span>
          </button>

          {activeFilter !== 'all' ? (
            <button
              onClick={() => setActiveFilter('all')}
              className="btn btn-secondary btn-sm"
              style={{
                marginLeft: 'auto',
                fontSize: '0.78rem',
                padding: '4px 10px',
                color: '#2563eb',
                borderColor: '#bfdbfe'
              }}
            >
              Show All Days
            </button>
          ) : (
            <div style={{ marginLeft: 'auto', color: '#64748b', fontSize: '0.8rem' }}>
              Click any legend tag to filter days
            </div>
          )}
        </div>

        {/* Calendar Grid */}
        <div style={{ padding: '24px 28px' }}>
          {/* Day of week headers */}
          <div style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(7, 1fr)',
            gap: '12px',
            textAlign: 'center',
            fontWeight: 700,
            color: '#475569',
            fontSize: '0.82rem',
            marginBottom: '12px',
            textTransform: 'uppercase',
            letterSpacing: '0.05em'
          }}>
            <div style={{ color: '#dc2626' }}>SUN</div>
            <div>MON</div>
            <div>TUE</div>
            <div>WED</div>
            <div>THU</div>
            <div>FRI</div>
            <div style={{ color: '#2563eb' }}>SAT</div>
          </div>

          {/* Days Grid */}
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(7, 1fr)', gap: '12px' }}>
            {/* Leading blank days */}
            {leadingBlanks.map((_, i) => (
              <div
                key={`blank-${i}`}
                style={{
                  background: '#f8fafc',
                  border: '1px dashed #e2e8f0',
                  borderRadius: '12px',
                  minHeight: '100px',
                  opacity: 0.4
                }}
              />
            ))}

            {/* Actual Month Days */}
            {calendarData.map((d) => {
              const dateObj = new Date(d.date + 'T00:00:00');
              const dayNum = dateObj.getDate();
              const isToday = d.date === todayStr;

              const isFullyBooked = d.status === 'fully_booked' || (d.total_sections > 0 && d.available_sections === 0);
              const isPartiallyBooked = !isFullyBooked && (d.status === 'partially_booked' || (d.booked_sections > 0 && d.available_sections > 0));

              const currentCategory = isFullyBooked
                ? 'fully_booked'
                : isPartiallyBooked
                  ? 'partially_booked'
                  : 'available';

              const matchesFilter = activeFilter === 'all' || activeFilter === currentCategory;

              let bg = '#f0fdf4';
              let borderColor = '#bbf7d0';
              let numColor = '#15803d';
              let badgeBg = '#dcfce7';
              let badgeText = '#166534';
              let statusLabel = 'Available';

              if (isFullyBooked) {
                bg = '#fef2f2';
                borderColor = '#fecaca';
                numColor = '#b91c1c';
                badgeBg = '#fee2e2';
                badgeText = '#991b1b';
                statusLabel = 'Full';
              } else if (isPartiallyBooked) {
                bg = '#fffbeb';
                borderColor = '#fde68a';
                numColor = '#b45309';
                badgeBg = '#fef3c7';
                badgeText = '#854d0e';
                statusLabel = 'Partial';
              }

              return (
                <div
                  key={d.date}
                  onClick={() => handleSelectDay(d)}
                  style={{
                    backgroundColor: bg,
                    border: `1.5px solid ${borderColor}`,
                    borderRadius: '12px',
                    padding: '12px 14px',
                    minHeight: '104px',
                    cursor: 'pointer',
                    transition: 'all 0.2s cubic-bezier(0.4, 0, 0.2, 1)',
                    display: 'flex',
                    flexDirection: 'column',
                    justifyContent: 'space-between',
                    position: 'relative',
                    opacity: matchesFilter ? 1 : 0.18,
                    filter: matchesFilter ? 'none' : 'grayscale(100%)',
                    transform: matchesFilter ? 'none' : 'scale(0.96)',
                    boxShadow: isToday
                      ? '0 0 0 2px #2563eb'
                      : (activeFilter !== 'all' && matchesFilter)
                        ? `0 0 0 2px ${borderColor}`
                        : '0 1px 3px rgba(0,0,0,0.02)'
                  }}
                  onMouseEnter={(e) => {
                    if (matchesFilter) {
                      e.currentTarget.style.transform = 'translateY(-3px)';
                      e.currentTarget.style.boxShadow = '0 8px 16px -2px rgba(0, 0, 0, 0.08)';
                    }
                  }}
                  onMouseLeave={(e) => {
                    if (matchesFilter) {
                      e.currentTarget.style.transform = 'none';
                      e.currentTarget.style.boxShadow = isToday
                        ? '0 0 0 2px #2563eb'
                        : (activeFilter !== 'all' && matchesFilter)
                          ? `0 0 0 2px ${borderColor}`
                          : '0 1px 3px rgba(0,0,0,0.02)';
                    }
                  }}
                >
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                      <span style={{ fontWeight: 800, fontSize: '1.25rem', color: numColor, lineHeight: 1 }}>
                        {dayNum}
                      </span>
                      {isToday && (
                        <span style={{
                          backgroundColor: '#2563eb',
                          color: 'white',
                          fontSize: '0.65rem',
                          fontWeight: 700,
                          padding: '1px 6px',
                          borderRadius: '9999px',
                          textTransform: 'uppercase'
                        }}>
                          Today
                        </span>
                      )}
                    </div>

                    <span style={{
                      backgroundColor: badgeBg,
                      color: badgeText,
                      fontSize: '0.68rem',
                      fontWeight: 700,
                      padding: '2px 8px',
                      borderRadius: '6px',
                      textTransform: 'uppercase'
                    }}>
                      {statusLabel}
                    </span>
                  </div>

                  <div style={{ marginTop: '8px' }}>
                    <div style={{ fontSize: '0.75rem', fontWeight: 600, color: '#334155' }}>
                      {d.available_sections !== undefined
                        ? `${d.available_sections} / ${d.total_sections} free`
                        : `${d.booked_sections || 0} booked`}
                    </div>
                    <div style={{ fontSize: '0.7rem', color: '#64748b', marginTop: '2px' }}>
                      {d.booked_sections > 0 ? `${d.booked_sections} booked` : 'Open for events'}
                    </div>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      </div>

      {/* Date Inspection Modal */}
      {selectedDay && (
        <Modal
          isOpen={!!selectedDay}
          onClose={() => { setSelectedDay(null); setDayDetails(null); }}
          title={`Facility Schedule for ${selectedDay.date}`}
          footer={
            <button
              onClick={() => { setSelectedDay(null); setDayDetails(null); }}
              className="btn btn-secondary btn-sm"
            >
              Close
            </button>
          }
        >
          {dayLoading ? (
            <div style={{ textAlign: 'center', padding: '36px', color: '#64748b' }}>
              <RefreshCw size={22} className="spin" style={{ margin: '0 auto 10px', display: 'block' }} />
              Loading facility schedule...
            </div>
          ) : (
            <div>
              <div style={{
                background: '#f8fafc',
                border: '1px solid #e2e8f0',
                borderRadius: '10px',
                padding: '14px 18px',
                marginBottom: '18px',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between'
              }}>
                <div>
                  <span style={{ fontSize: '0.78rem', color: '#64748b', textTransform: 'uppercase', fontWeight: 600 }}>
                    Date Selected
                  </span>
                  <div style={{ fontSize: '1.1rem', fontWeight: 800, color: '#0f172a' }}>
                    {new Date(selectedDay.date + 'T00:00:00').toLocaleDateString('en-IN', {
                      weekday: 'long',
                      year: 'numeric',
                      month: 'long',
                      day: 'numeric'
                    })}
                  </div>
                </div>

                <div style={{ textAlign: 'right' }}>
                  <span style={{ fontSize: '0.78rem', color: '#64748b', textTransform: 'uppercase', fontWeight: 600 }}>
                    Availability
                  </span>
                  <div style={{ fontWeight: 700, color: selectedDay.status === 'fully_booked' ? '#dc2626' : '#16a34a' }}>
                    {selectedDay.available_sections !== undefined
                      ? `${selectedDay.available_sections} of ${selectedDay.total_sections} Sections Free`
                      : 'Checked'}
                  </div>
                </div>
              </div>

              <h4 style={{ fontSize: '0.92rem', fontWeight: 700, marginBottom: '12px', color: '#0f172a', textTransform: 'uppercase', letterSpacing: '0.04em' }}>
                Hall Section Status
              </h4>

              <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
                {dayDetails?.sections && dayDetails.sections.length > 0 ? (
                  dayDetails.sections.map((s) => (
                    <div
                      key={s.section_id}
                      style={{
                        border: '1.5px solid',
                        borderColor: s.is_booked ? '#fecaca' : '#bbf7d0',
                        borderRadius: '10px',
                        padding: '14px 18px',
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'space-between',
                        background: s.is_booked ? '#fef2f2' : '#f0fdf4'
                      }}
                    >
                      <div>
                        <div style={{ fontWeight: 700, fontSize: '0.98rem', color: '#0f172a' }}>
                          {s.section_name}
                        </div>
                        <div style={{ fontSize: '0.8rem', color: '#64748b', marginTop: '3px' }}>
                          Daily Tariff: <strong>₹{Number(s.price_per_day).toLocaleString('en-IN')}</strong> | Capacity: {s.capacity} Guests
                        </div>
                        {s.has_ac && (
                          <span style={{ fontSize: '0.72rem', color: '#2563eb', fontWeight: 600 }}>
                            ❄ Air Conditioned
                          </span>
                        )}
                      </div>

                      <div style={{ textAlign: 'right' }}>
                        {s.is_booked ? (
                          <div>
                            <span className="badge badge-rejected" style={{ fontWeight: 700 }}>
                              Reserved
                            </span>
                            {s.booking && (
                              <div style={{ fontSize: '0.75rem', color: '#b91c1c', marginTop: '4px', fontWeight: 600 }}>
                                #{s.booking.booking_number || s.booking.id}
                              </div>
                            )}
                          </div>
                        ) : (
                          <span className="badge badge-confirmed" style={{ fontWeight: 700 }}>
                            Available to Book
                          </span>
                        )}
                      </div>
                    </div>
                  ))
                ) : (
                  <div style={{ textAlign: 'center', padding: '24px', color: '#64748b' }}>
                    All sections are open and available for reservation on this date.
                  </div>
                )}
              </div>
            </div>
          )}
        </Modal>
      )}
    </div>
  );
}
