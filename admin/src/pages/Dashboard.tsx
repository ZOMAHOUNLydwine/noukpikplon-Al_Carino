import { MOCK_STATS } from "../data/mockData";
import { Users, DollarSign, Target, TrendingUp } from "lucide-react";
import { Area, AreaChart, ResponsiveContainer, Tooltip, XAxis, YAxis, CartesianGrid } from "recharts";
import { cn } from "../lib/utils";

function StatCard({ title, value, icon: Icon, trend, colorClass }: any) {
  return (
    <div className="bg-white p-6 rounded-[28px] bento-shadow border border-[#2E7300]/10 flex flex-col justify-between relative overflow-hidden group">
      <div className="absolute top-0 right-0 p-4 opacity-10 transform translate-x-4 -translate-y-4 group-hover:scale-110 transition-transform">
        <Icon size={100} className={colorClass} />
      </div>
      <div className="flex justify-between items-start relative z-10">
        <div>
          <p className="text-xs font-semibold uppercase opacity-60 tracking-wider mb-2">{title}</p>
          <h3 className={cn("text-4xl font-black", colorClass)}>{value}</h3>
        </div>
        <div className="p-2 rounded-xl bg-gray-50 border border-gray-100 shadow-sm text-brand-primary">
          <Icon size={20} />
        </div>
      </div>
      <div className="mt-6 flex justify-between items-end relative z-10">
        <span className="text-[10px] opacity-40 uppercase font-bold tracking-widest">vs mois dernier</span>
        <span className="text-[11px] text-green-700 bg-green-100 px-2 py-1 rounded-lg font-bold flex items-center">
          <TrendingUp size={12} className="mr-1" /> {trend}
        </span>
      </div>
    </div>
  );
}

export default function Dashboard() {
  return (
    <div className="space-y-8 pb-10">
      <header className="flex justify-between items-center">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Vue d'ensemble</h1>
          <p className="opacity-60 mt-1 text-sm font-medium">Bon retour ! Voici ce qu'il se passe sur LingoVibe.</p>
        </div>
      </header>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        <StatCard 
          title="Utilisateurs Actifs" 
          value={MOCK_STATS.activeUsers.toLocaleString()} 
          icon={Users} 
          trend="+12%" 
          colorClass="text-[#2E7300]"
        />
        <StatCard 
          title="Revenus Mensuels" 
          value={`$${MOCK_STATS.revenue.toLocaleString()}`} 
          icon={DollarSign} 
          trend="+8%" 
          colorClass="text-[#2E7300]"
        />
        <StatCard 
          title="Taux de Complétion" 
          value={`${MOCK_STATS.completionRate}%`} 
          icon={Target} 
          trend="+3%" 
          colorClass="text-[#2E7300]"
        />
      </div>

      <div className="glass rounded-[32px] p-8 bento-shadow flex flex-col border border-[#2E7300]/10">
        <div className="flex items-center justify-between mb-8">
          <div>
            <h2 className="text-xl font-bold">Activité Hebdomadaire</h2>
            <p className="opacity-60 text-sm font-medium mt-1">Volume d'utilisateurs et revenus générés</p>
          </div>
          <div className="flex gap-4">
            <div className="flex items-center gap-2 font-bold text-xs uppercase tracking-wider opacity-60">
              <div className="w-3 h-3 rounded-full bg-[#2E7300]"></div> Utilisateurs
            </div>
            <div className="flex items-center gap-2 font-bold text-xs uppercase tracking-wider opacity-60">
              <div className="w-3 h-3 rounded-full bg-[#84FB42]"></div> Revenus
            </div>
          </div>
        </div>
        
        <div className="h-[400px] w-full">
          <ResponsiveContainer width="100%" height="100%" minWidth={0}>
            <AreaChart data={MOCK_STATS.activityData} margin={{ top: 10, right: 10, left: 20, bottom: 0 }}>
              <defs>
                <linearGradient id="colorUsers" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#2E7300" stopOpacity={0.3}/>
                  <stop offset="95%" stopColor="#2E7300" stopOpacity={0}/>
                </linearGradient>
                <linearGradient id="colorRev" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#84FB42" stopOpacity={0.5}/>
                  <stop offset="95%" stopColor="#84FB42" stopOpacity={0}/>
                </linearGradient>
              </defs>
              <CartesianGrid strokeDasharray="3 3" vertical={false} stroke="rgba(0,0,0,0.05)" />
              <XAxis dataKey="name" axisLine={false} tickLine={false} tick={{ fill: '#313C0F', opacity: 0.6, fontWeight: 500 }} dy={10} />
              <YAxis axisLine={false} tickLine={false} tick={{ fill: '#313C0F', opacity: 0.6, fontWeight: 500 }} width={60} dx={-10} />
              <Tooltip 
                contentStyle={{ borderRadius: '16px', border: 'none', boxShadow: '0 8px 30px rgba(0,0,0,0.1)', backgroundColor: 'rgba(255,255,255,0.9)', backdropFilter: 'blur(10px)' }}
                itemStyle={{ fontWeight: 600 }}
              />
              <Area type="monotone" dataKey="users" stroke="#2E7300" strokeWidth={3} fillOpacity={1} fill="url(#colorUsers)" />
              <Area type="monotone" dataKey="revenue" stroke="#84FB42" strokeWidth={3} fillOpacity={1} fill="url(#colorRev)" />
            </AreaChart>
          </ResponsiveContainer>
        </div>
      </div>
    </div>
  );
}
