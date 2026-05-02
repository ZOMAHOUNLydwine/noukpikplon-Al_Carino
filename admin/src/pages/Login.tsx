import React, { useState } from "react";
import api from "../lib/api";

export default function Login({ onLogin }: { onLogin: () => void }) {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError("");
    try {
      const params = new URLSearchParams();
      params.append('username', email);
      params.append('password', password);
      
      const response = await api.post("/auth/login/access-token", params, {
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
      });
      
      localStorage.setItem("admin_token", response.data.access_token);
      onLogin();
    } catch (err: any) {
      setError(err.response?.data?.detail || "Erreur lors de la connexion");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-[#FBFFE2]">
      <div className="bg-white p-8 rounded-[32px] shadow-2xl w-full max-w-md border border-[#2E7300]/10">
        <div className="text-center mb-8">
          <h1 className="text-3xl font-bold text-[#2E7300]">LingoVibe Admin</h1>
          <p className="text-gray-500 mt-2">Connectez-vous pour gérer la plateforme</p>
        </div>
        
        {error && <div className="bg-red-50 text-red-500 p-4 rounded-xl mb-6 text-sm font-medium">{error}</div>}
        
        <form onSubmit={handleSubmit} className="space-y-6">
          <div>
            <label className="block text-sm font-bold text-[#313C0F]/60 mb-2">EMAIL</label>
            <input 
              type="email" 
              required
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              className="w-full bg-[#FBFFE2]/30 border border-[#2E7300]/10 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-[#84FB42]/50 transition-all"
              placeholder="admin@lingovibe.com"
            />
          </div>
          <div>
            <label className="block text-sm font-bold text-[#313C0F]/60 mb-2">MOT DE PASSE</label>
            <input 
              type="password" 
              required
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="w-full bg-[#FBFFE2]/30 border border-[#2E7300]/10 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-[#84FB42]/50 transition-all"
              placeholder="••••••••"
            />
          </div>
          <button 
            type="submit"
            disabled={loading}
            className="w-full bg-[#2E7300] text-white font-bold py-4 rounded-2xl shadow-lg hover:brightness-110 transition-all disabled:opacity-50"
          >
            {loading ? "CONNEXION..." : "SE CONNECTER"}
          </button>
        </form>
      </div>
    </div>
  );
}
