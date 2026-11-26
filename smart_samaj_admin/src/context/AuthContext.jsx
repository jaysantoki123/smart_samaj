import React, { createContext, useContext, useState, useEffect } from 'react';
import api from '../services/api';

const AuthContext = createContext(null);

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(() => {
    try {
      const saved = localStorage.getItem('smart_samaj_admin_user');
      return saved ? JSON.parse(saved) : null;
    } catch {
      return null;
    }
  });
  const [token, setToken] = useState(() => localStorage.getItem('smart_samaj_admin_token') || null);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    const handleLogout = () => {
      setUser(null);
      setToken(null);
    };
    window.addEventListener('auth_logout', handleLogout);
    return () => window.removeEventListener('auth_logout', handleLogout);
  }, []);

  const sendOtp = async (mobile_number) => {
    const res = await api.post('/auth/send-otp', { mobile_number });
    return res.data;
  };

  const verifyOtp = async (mobile_number, otp_code) => {
    setLoading(true);
    try {
      const res = await api.post('/auth/verify-otp', { mobile_number, otp_code });
      if (res.data && res.data.success) {
        const { user: userData, accessToken } = res.data.data;
        if (userData.role !== 'admin') {
          throw new Error('Access denied: You do not have administrator privileges.');
        }
        setUser(userData);
        setToken(accessToken);
        localStorage.setItem('smart_samaj_admin_token', accessToken);
        localStorage.setItem('smart_samaj_admin_user', JSON.stringify(userData));
        return { success: true };
      }
      throw new Error(res.data?.message || 'Verification failed');
    } finally {
      setLoading(false);
    }
  };

  const directLoginWithToken = (tokenValue, userDetails) => {
    setUser(userDetails);
    setToken(tokenValue);
    localStorage.setItem('smart_samaj_admin_token', tokenValue);
    localStorage.setItem('smart_samaj_admin_user', JSON.stringify(userDetails));
  };

  const logout = () => {
    localStorage.removeItem('smart_samaj_admin_token');
    localStorage.removeItem('smart_samaj_admin_user');
    setUser(null);
    setToken(null);
  };

  const updateUserData = (newUserData) => {
    setUser(prev => {
      const updated = { ...prev, ...newUserData };
      localStorage.setItem('smart_samaj_admin_user', JSON.stringify(updated));
      return updated;
    });
  };

  return (
    <AuthContext.Provider
      value={{
        user,
        token,
        isAuthenticated: !!token && !!user,
        loading,
        sendOtp,
        verifyOtp,
        directLoginWithToken,
        logout,
        updateUserData
      }}
    >
      {children}
    </AuthContext.Provider>
  );
};

export const useAuth = () => useContext(AuthContext);
