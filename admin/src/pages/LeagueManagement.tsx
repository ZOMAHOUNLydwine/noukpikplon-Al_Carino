import { useState, useEffect } from "react";
import api from "../lib/api";
import { Trophy, Plus, Trash2, Edit2, Shield } from "lucide-react";
import { cn } from "../lib/utils";
import { toast } from "sonner";
import ConfirmModal from "../components/ConfirmModal";

function LeagueModal({ league, onClose, onSave }: { league?: any, onClose: () => void, onSave: (league: any) => void }) {
  const [loading, setLoading] = useState(false);
  const [formData, setFormData] = useState(league || {
    name: "",
    min_xp: 0,
    order: 0,
    icon_url: ""
  });

  const handleSave = async () => {
    setLoading(true);
    try {
      let response;
      if (league?.id) {
        response = await api.put(`/social/leagues/${league.id}`, formData);
      } else {
        response = await api.post("/social/leagues", formData);
        // Check api.py registration: api_router.include_router(social.router, prefix="/social", tags=["social"])
        // Endpoint in social.py: @router.post("/leagues", ...)
        // So total path is /api/v1/social/leagues
      }
      onSave(response.data);
      onClose();
      toast.success("Ligue enregistrée !");
    } catch (err) {
      console.error(err);
      toast.error("Erreur lors de l'enregistrement");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="fixed inset-0 bg-[#313C0F]/20 backdrop-blur-sm z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-[32px] w-full max-w-md shadow-2xl flex flex-col bento-shadow border border-[#2E7300]/10">
        <div className="p-6 border-b border-[#2E7300]/10 flex justify-between items-center bg-[#FBFFE2]/30 rounded-t-[32px]">
          <h2 className="text-xl font-bold">{league ? "Modifier" : "Créer"} une Ligue</h2>
          <button onClick={onClose} className="p-2 hover:bg-gray-100 rounded-full transition-colors opacity-60 hover:opacity-100">
            <Plus size={20} className="rotate-45" />
          </button>
        </div>
        <div className="p-6 space-y-4">
          <div>
            <label className="block text-[10px] font-black uppercase opacity-40 mb-2 tracking-widest">Nom de la ligue</label>
            <input 
              type="text" 
              value={formData.name}
              onChange={(e) => setFormData({...formData, name: e.target.value})}
              placeholder="ex: Bronze, Argent, Or..."
              className="w-full bg-white border border-[#2E7300]/10 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-[#84FB42]/50 transition-all font-medium text-sm bento-shadow" 
            />
          </div>
          <div>
            <label className="block text-[10px] font-black uppercase opacity-40 mb-2 tracking-widest">XP Minimum requis</label>
            <input 
              type="number" 
              value={formData.min_xp}
              onChange={(e) => setFormData({...formData, min_xp: parseInt(e.target.value)})}
              className="w-full bg-white border border-[#2E7300]/10 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-[#84FB42]/50 transition-all font-medium text-sm bento-shadow" 
            />
          </div>
          <div>
            <label className="block text-[10px] font-black uppercase opacity-40 mb-2 tracking-widest">Ordre d'affichage</label>
            <input 
              type="number" 
              value={formData.order}
              onChange={(e) => setFormData({...formData, order: parseInt(e.target.value)})}
              className="w-full bg-white border border-[#2E7300]/10 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-[#84FB42]/50 transition-all font-medium text-sm bento-shadow" 
            />
          </div>
          <div>
            <label className="block text-[10px] font-black uppercase opacity-40 mb-2 tracking-widest">URL de l'icône (Optionnel)</label>
            <input 
              type="text" 
              value={formData.icon_url}
              onChange={(e) => setFormData({...formData, icon_url: e.target.value})}
              placeholder="https://..."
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
            {loading ? 'ENREGISTREMENT...' : (league ? 'Enregistrer' : 'Créer')}
          </button>
        </div>
      </div>
    </div>
  )
}

export default function LeagueManagement() {
  const [leagues, setLeagues] = useState<any[]>([]);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [editingLeague, setEditingLeague] = useState<any>(null);
  const [loading, setLoading] = useState(true);
  const [confirmConfig, setConfirmConfig] = useState<{
    isOpen: boolean;
    title: string;
    message: string;
    onConfirm: () => void;
    loading?: boolean;
  }>({
    isOpen: false,
    title: "",
    message: "",
    onConfirm: () => {},
  });

  useEffect(() => {
    fetchLeagues();
  }, []);

  const fetchLeagues = async () => {
    try {
      const response = await api.get("/social/leagues");
      setLeagues(response.data);
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  const handleDelete = (id: number) => {
    setConfirmConfig({
      isOpen: true,
      title: "Supprimer la ligue ?",
      message: "Cette action est irréversible.",
      onConfirm: async () => {
        setConfirmConfig(prev => ({ ...prev, loading: true }));
        try {
          await api.delete(`/social/leagues/${id}`);
          setLeagues(leagues.filter(l => l.id !== id));
          toast.success("Ligue supprimée");
        } catch (err) {
          toast.error("Erreur lors de la suppression");
        } finally {
          setConfirmConfig({ isOpen: false, title: "", message: "", onConfirm: () => {} });
        }
      }
    });
  };

  return (
    <div className="space-y-8 pb-10">
      <header className="flex justify-between items-center">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Gestion des Ligues</h1>
          <p className="opacity-60 mt-1 text-sm font-medium">Définissez les paliers de progression pour les utilisateurs.</p>
        </div>
        <button 
          onClick={() => setIsModalOpen(true)}
          className="bg-[#84FB42] text-[#2E7300] px-5 py-2.5 rounded-2xl text-sm font-bold bento-shadow flex items-center gap-2 hover:brightness-105 transition-all"
        >
          <Plus size={16} />
          Nouvelle Ligue
        </button>
      </header>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {loading ? (
          <div className="col-span-full p-12 text-center font-bold opacity-40 italic">Chargement...</div>
        ) : leagues.map((league) => (
          <div key={league.id} className="glass p-8 rounded-[32px] bento-shadow flex flex-col border border-[#2E7300]/10 hover:-translate-y-1 transition-transform group">
            <div className="flex justify-between items-start mb-6">
              <div className="w-14 h-14 rounded-2xl bg-[#FBFFE2] flex items-center justify-center text-[#2E7300] shadow-sm">
                <Trophy size={28} />
              </div>
              <div className="flex gap-2 opacity-0 group-hover:opacity-100 transition-opacity">
                <button 
                  onClick={() => setEditingLeague(league)}
                  className="p-2 hover:bg-gray-100 rounded-lg text-blue-600"
                >
                  <Edit2 size={16} />
                </button>
                <button 
                  onClick={() => handleDelete(league.id)}
                  className="p-2 hover:bg-red-50 rounded-lg text-red-500"
                >
                  <Trash2 size={16} />
                </button>
              </div>
            </div>
            
            <h3 className="text-xl font-bold mb-1">{league.name}</h3>
            <p className="opacity-60 text-sm font-medium mb-6">Ordre: {league.order}</p>
            
            <div className="mt-auto flex items-center justify-between">
              <div className="flex items-center gap-2 px-3 py-1 bg-[#84FB42]/10 text-[#2E7300] rounded-lg text-xs font-bold">
                <Shield size={12} />
                {league.min_xp.toLocaleString()} XP requis
              </div>
            </div>
          </div>
        ))}
        {leagues.length === 0 && !loading && (
          <div className="col-span-full p-12 text-center opacity-40 italic">Aucune ligue configurée.</div>
        )}
      </div>

      {(isModalOpen || editingLeague) && (
        <LeagueModal 
          league={editingLeague}
          onClose={() => {
            setIsModalOpen(false);
            setEditingLeague(null);
          }}
          onSave={(newLeague) => {
            if (editingLeague) {
              setLeagues(leagues.map(l => l.id === newLeague.id ? newLeague : l));
            } else {
              setLeagues([...leagues, newLeague].sort((a,b) => a.order - b.order));
            }
          }}
        />
      )}

      <ConfirmModal 
        isOpen={confirmConfig.isOpen}
        title={confirmConfig.title}
        message={confirmConfig.message}
        onConfirm={confirmConfig.onConfirm}
        onCancel={() => setConfirmConfig({ isOpen: false, title: "", message: "", onConfirm: () => {} })}
        loading={confirmConfig.loading}
      />
    </div>
  );
}
