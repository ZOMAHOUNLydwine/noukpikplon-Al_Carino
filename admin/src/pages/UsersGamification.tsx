import { useState, useEffect } from "react";
import api from "../lib/api";
import { Search, Flame, Gem, Heart, ShieldAlert, ShieldCheck, Plus } from "lucide-react";
import { cn } from "../lib/utils";
import Select from "../components/Select";

const PLAN_OPTIONS = [
  { value: "all", label: "Tous les plans" },
  { value: "pro", label: "Pro uniquement" },
  { value: "free", label: "Gratuit uniquement" },
];

function UserModal({ user, onClose, onSave }: { user: any, onClose: () => void, onSave: (updatedUser: any) => void }) {
  const [streak, setStreak] = useState(user.streak);
  const [gems, setGems] = useState(user.gems);
  const [loading, setLoading] = useState(false);

  const handleSave = async () => {
    setLoading(true);
    try {
      const response = await api.put(`/users/${user.id}`, {
        streak,
        gems,
      });
      onSave(response.data);
      onClose();
    } catch (err) {
      console.error("Failed to save user", err);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="fixed inset-0 bg-[#313C0F]/20 backdrop-blur-sm z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-[32px] w-full max-w-md shadow-2xl flex flex-col bento-shadow border border-[#2E7300]/10">
        <div className="p-6 border-b border-[#2E7300]/10 flex justify-between items-center bg-[#FBFFE2]/30 rounded-t-[32px]">
          <h2 className="text-xl font-bold">Gérer {user.full_name}</h2>
          <button onClick={onClose} className="p-2 hover:bg-gray-100 rounded-full transition-colors opacity-60 hover:opacity-100">
            <Plus size={20} className="rotate-45" />
          </button>
        </div>
        <div className="p-6 space-y-4">
          <div className="flex items-center gap-4 mb-6">
             <div className="w-16 h-16 rounded-full bg-blue-100 text-blue-600 flex items-center justify-center font-bold text-2xl">
               {user.full_name?.charAt(0)}
             </div>
             <div>
               <h3 className="font-bold text-lg">{user.full_name}</h3>
               <span className="text-xs font-bold text-[#2E7300] bg-[#2E7300]/10 px-2 py-1 rounded-md uppercase tracking-wider">PRO</span>
             </div>
          </div>
          <div>
            <label className="block text-sm font-bold text-[#313C0F]/60 mb-2">FLAMMES (STREAK)</label>
            <input 
              type="number" 
              value={streak} 
              onChange={(e) => setStreak(parseInt(e.target.value))}
              className="w-full bg-white border border-[#2E7300]/10 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-[#84FB42]/50 transition-all font-medium text-sm bento-shadow" 
            />
          </div>
          <div>
             <label className="block text-sm font-bold text-[#313C0F]/60 mb-2">DIAMANTS (GEMS)</label>
             <input 
              type="number" 
              value={gems} 
              onChange={(e) => setGems(parseInt(e.target.value))}
              className="w-full bg-white border border-[#2E7300]/10 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-[#84FB42]/50 transition-all font-medium text-sm bento-shadow" 
            />
          </div>
        </div>
        <div className="p-6 border-t border-[#2E7300]/10 bg-[#FBFFE2]/10 flex justify-end gap-3 rounded-b-[32px]">
          <button onClick={onClose} className="px-6 py-2.5 rounded-xl font-bold text-sm bg-white border border-gray-200 hover:bg-gray-50 transition-colors">Annuler</button>
          <button 
            onClick={handleSave} 
            disabled={loading}
            className="px-6 py-2.5 rounded-xl font-bold text-sm bg-[#84FB42] text-[#2E7300] hover:brightness-105 transition-all shadow-sm disabled:opacity-50"
          >
            {loading ? "ENREGISTREMENT..." : "ENREGISTRER"}
          </button>
        </div>
      </div>
    </div>
  )
}

export default function UsersGamification() {
  const [users, setUsers] = useState<any[]>([]);
  const [filterPlan, setFilterPlan] = useState("all");
  const [editingUserId, setEditingUserId] = useState<number | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchUsers();
  }, []);

  const fetchUsers = async () => {
    try {
      const response = await api.get("/users/");
      setUsers(response.data);
    } catch (err) {
      console.error("Failed to fetch users", err);
    } finally {
      setLoading(false);
    }
  };

  if (loading) return <div className="p-8 text-center font-bold">Chargement des utilisateurs...</div>;

  return (
    <div className="space-y-8 pb-10">
      <header className="flex justify-between items-center">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Utilisateurs & Gamification</h1>
          <p className="opacity-60 mt-1 text-sm font-medium">Gérez la communauté et l'économie du jeu.</p>
        </div>
      </header>

      <div className="glass rounded-[32px] p-6 bento-shadow flex flex-col border border-[#2E7300]/10 bg-white">
        <div className="flex justify-between items-center mb-6">
          <div className="relative w-96">
            <Search className="absolute left-4 top-1/2 -translate-y-1/2 text-[#2E7300]/40" size={20} />
            <input 
              type="text" 
              placeholder="Rechercher un utilisateur..." 
              className="w-full bg-white border border-[#2E7300]/10 rounded-xl pl-12 pr-4 py-3 focus:outline-none focus:ring-2 focus:ring-[#84FB42]/50 transition-all font-medium text-sm bento-shadow"
            />
          </div>
          <div className="flex gap-2">
            <Select options={PLAN_OPTIONS} value={filterPlan} onChange={setFilterPlan} className="w-48" />
          </div>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full text-left border-collapse">
            <thead>
              <tr className="border-b border-[#2E7300]/10">
                <th className="pb-4 font-bold text-xs uppercase opacity-40 tracking-wider">Utilisateur</th>
                <th className="pb-4 font-bold text-xs uppercase opacity-40 tracking-wider">Plan</th>
                <th className="pb-4 font-bold text-xs uppercase opacity-40 tracking-wider">XP Total</th>
                <th className="pb-4 font-bold text-xs uppercase opacity-40 tracking-wider">Gamification</th>
                <th className="pb-4 font-bold text-xs uppercase opacity-40 tracking-wider text-right pr-4">Actions</th>
              </tr>
            </thead>
            <tbody>
              {users.map((user) => (
                <tr key={user.id} className="border-b border-[#2E7300]/5 hover:bg-[#FBFFE2]/30 transition-colors">
                  <td className="py-5">
                    <div className="flex items-center gap-3">
                      <div className={cn(
                        "w-10 h-10 rounded-full flex items-center justify-center font-bold bg-blue-100 text-blue-600"
                      )}>
                        {user.full_name?.charAt(0)}
                      </div>
                      <div className="flex flex-col">
                        <span className="font-bold text-sm">{user.full_name}</span>
                        <span className="text-[11px] opacity-50">{user.xp.toLocaleString()} XP • {user.streak} 🔥</span>
                      </div>
                    </div>
                  </td>
                  <td className="py-5">
                    <span className={cn(
                      "text-xs font-bold text-[#2E7300]"
                    )}>
                      PRO
                    </span>
                  </td>
                  <td className="py-5 font-bold text-sm">
                    {user.xp.toLocaleString()}
                  </td>
                  <td className="py-5">
                    <div className="flex gap-4">
                      <div className="flex items-center gap-1 text-orange-500 font-bold text-sm">
                        <Flame size={16} /> {user.streak}
                      </div>
                      <div className="flex items-center gap-1 text-blue-500 font-bold text-sm">
                        <Gem size={16} /> {user.gems}
                      </div>
                      <div className="flex items-center gap-1 text-red-500 font-bold text-sm">
                        <Heart size={16} /> {user.hearts}
                      </div>
                    </div>
                  </td>
                  <td className="py-5 text-right pr-4">
                    <button 
                      className="text-xs font-bold text-[#2E7300] underline"
                      onClick={() => setEditingUserId(user.id)}
                    >
                      Gérer
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      {editingUserId !== null && (
        <UserModal 
          user={users.find(u => u.id === editingUserId)} 
          onClose={() => setEditingUserId(null)} 
          onSave={(updatedUser) => {
            setUsers(users.map(u => u.id === updatedUser.id ? updatedUser : u));
          }}
        />
      )}
    </div>
  );
}
