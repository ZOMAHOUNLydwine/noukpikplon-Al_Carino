import { Layers, Headphones, MessageCircle, ArrowRight, ArrowLeft, Plus, Trash2 } from "lucide-react";
import { useState, useEffect } from "react";
import api from "../lib/api";
import Select from "../components/Select";
import { cn } from "../lib/utils";
import MediaUpload from "../components/MediaUpload";
import { toast } from "sonner";
import ConfirmModal from "../components/ConfirmModal";

function AddContentModal({ moduleName, initialData, levels, onClose, onSave }: { moduleName: string, initialData?: any, levels: any[], onClose: () => void, onSave: (data: any) => void }) {
  const [loading, setLoading] = useState(false);
  const [formData, setFormData] = useState<any>(initialData || {
    word: '',
    translation: '',
    example: '',
    audio_url: '',
    transcript: '',
    text_to_speak: '',
    difficulty: levels[0]?.code || 'a1'
  });

  const handleSave = async () => {
    setLoading(true);
    try {
      let endpoint = "";
      if (moduleName === "Flashcards") endpoint = "/learning/practice/flashcards";
      else if (moduleName === "Sprints d'écoute") endpoint = "/learning/practice/listening";
      else if (moduleName === "Ateliers d'expression") endpoint = "/learning/practice/speaking";

      let payload = { ...formData };
      if (moduleName === "Sprints d'écoute" && formData.options_text) {
        payload.options = formData.options_text.split('\n').filter((s: string) => s.trim() !== '');
      }

      let response;
      if (initialData?.id) {
        response = await api.put(`${endpoint}/${initialData.id}`, payload);
      } else {
        response = await api.post(endpoint, payload);
      }
      onSave(response.data);
      onClose();
      toast.success("Enregistré avec succès !");
    } catch (err) {
      console.error(err);
      toast.error("Erreur lors de l'enregistrement");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="fixed inset-0 bg-[#313C0F]/20 backdrop-blur-sm z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-[32px] w-full max-w-lg shadow-2xl flex flex-col bento-shadow border border-[#2E7300]/10 max-h-[90vh]">
        <div className="p-6 border-b border-[#2E7300]/10 flex justify-between items-center bg-[#FBFFE2]/30 rounded-t-[32px]">
          <h2 className="text-xl font-bold">{initialData ? 'Modifier' : 'Ajouter'} - {moduleName}</h2>
          <button onClick={onClose} className="p-2 hover:bg-gray-100 rounded-full transition-colors opacity-60 hover:opacity-100">
            <Plus size={20} className="rotate-45" />
          </button>
        </div>
        <div className="p-6 space-y-4 overflow-y-auto">
          {moduleName === "Flashcards" && (
            <>
              <div>
                 <label className="block text-[10px] font-black uppercase opacity-40 mb-2 tracking-widest">Mot / Expression</label>
                 <input 
                  type="text" 
                  value={formData.word}
                  onChange={(e) => setFormData({...formData, word: e.target.value})}
                  className="w-full bg-white border border-[#2E7300]/10 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-[#84FB42]/50 transition-all font-medium text-sm bento-shadow" 
                />
              </div>
              <div>
                 <label className="block text-[10px] font-black uppercase opacity-40 mb-2 tracking-widest">Phonétique</label>
                 <input 
                  type="text" 
                  value={formData.phonetic || ''}
                  onChange={(e) => setFormData({...formData, phonetic: e.target.value})}
                  className="w-full bg-white border border-[#2E7300]/10 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-[#84FB42]/50 transition-all font-medium text-sm bento-shadow" 
                  placeholder="Ex: /kæt/"
                />
              </div>
              <div>
                 <label className="block text-[10px] font-black uppercase opacity-40 mb-2 tracking-widest">Traduction</label>
                 <input 
                  type="text" 
                  value={formData.translation}
                  onChange={(e) => setFormData({...formData, translation: e.target.value})}
                  className="w-full bg-white border border-[#2E7300]/10 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-[#84FB42]/50 transition-all font-medium text-sm bento-shadow" 
                />
              </div>
              <div>
                 <label className="block text-[10px] font-black uppercase opacity-40 mb-2 tracking-widest">Exemple</label>
                 <textarea 
                  value={formData.example}
                  onChange={(e) => setFormData({...formData, example: e.target.value})}
                  className="w-full bg-white border border-[#2E7300]/10 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-[#84FB42]/50 transition-all font-medium text-sm bento-shadow min-h-[80px]" 
                />
              </div>
              <MediaUpload 
                label="Audio du mot (Optionnel)"
                value={formData.audio_url}
                onChange={(url) => setFormData({...formData, audio_url: url})}
                type="audio"
              />
            </>
          )}

          {moduleName === "Sprints d'écoute" && (
            <>
              <MediaUpload 
                label="Audio du Sprint"
                value={formData.audio_url}
                onChange={(url) => setFormData({...formData, audio_url: url})}
                type="audio"
              />
              <div>
                 <label className="block text-[10px] font-black uppercase opacity-40 mb-2 tracking-widest">Transcription</label>
                 <textarea 
                  value={formData.transcript}
                  onChange={(e) => setFormData({...formData, transcript: e.target.value})}
                  className="w-full bg-white border border-[#2E7300]/10 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-[#84FB42]/50 transition-all font-medium text-sm bento-shadow min-h-[80px]" 
                />
              </div>
              <div>
                 <label className="block text-[10px] font-black uppercase opacity-40 mb-2 tracking-widest">Traduction</label>
                 <input 
                  type="text" 
                  value={formData.translation}
                  onChange={(e) => setFormData({...formData, translation: e.target.value})}
                  className="w-full bg-white border border-[#2E7300]/10 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-[#84FB42]/50 transition-all font-medium text-sm bento-shadow" 
                />
              </div>
            </>
          )}

          {moduleName === "Ateliers d'expression" && (
            <>
              <div>
                 <label className="block text-[10px] font-black uppercase opacity-40 mb-2 tracking-widest">Texte à prononcer</label>
                 <textarea 
                  value={formData.text_to_speak}
                  onChange={(e) => setFormData({...formData, text_to_speak: e.target.value})}
                  className="w-full bg-white border border-[#2E7300]/10 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-[#84FB42]/50 transition-all font-medium text-sm bento-shadow min-h-[80px]" 
                />
              </div>
              <MediaUpload 
                label="Audio de référence (Optionnel)"
                value={formData.audio_reference_url}
                onChange={(url) => setFormData({...formData, audio_reference_url: url})}
                type="audio"
              />
              <div>
                 <label className="block text-[10px] font-black uppercase opacity-40 mb-2 tracking-widest">Traduction</label>
                 <input 
                  type="text" 
                  value={formData.translation}
                  onChange={(e) => setFormData({...formData, translation: e.target.value})}
                  className="w-full bg-white border border-[#2E7300]/10 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-[#84FB42]/50 transition-all font-medium text-sm bento-shadow" 
                />
              </div>
            </>
          )}

          <div>
            <label className="block text-[10px] font-black uppercase opacity-40 mb-2 tracking-widest">Difficulté / Niveau</label>
            <Select 
              options={levels.map(l => ({ value: l.code, label: `${l.code.toUpperCase()} - ${l.name}` }))} 
              value={formData.difficulty || levels[0]?.code} 
              onChange={(v) => setFormData({...formData, difficulty: v})} 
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
            {loading ? 'ENREGISTREMENT...' : (initialData ? 'Enregistrer' : 'Créer')}
          </button>
        </div>
      </div>
    </div>
  )
}

export default function PracticeHub() {
  const [activeModule, setActiveModule] = useState<string | null>(null);
  const [isAddContentOpen, setIsAddContentOpen] = useState(false);
  const [editingItem, setEditingItem] = useState<any>(null);
  const [data, setData] = useState<any[]>([]);
  const [loading, setLoading] = useState(false);
  const [recentItems, setRecentItems] = useState<any[]>([]);
  const [stats, setStats] = useState({ flashcards: 0, listening: 0, speaking: 0 });
  const [levels, setLevels] = useState<any[]>([]);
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
    fetchGlobalStats();
    fetchRecentItems();
    fetchLevels();
  }, []);

  useEffect(() => {
    if (activeModule) {
      fetchModuleData();
    }
  }, [activeModule]);

  const fetchLevels = async () => {
    try {
      const response = await api.get("/learning/levels");
      setLevels(response.data);
    } catch (err) {
      console.error(err);
    }
  };

  const fetchGlobalStats = async () => {
    try {
      const [f, l, s] = await Promise.all([
        api.get("/learning/practice/flashcards"),
        api.get("/learning/practice/listening"),
        api.get("/learning/practice/speaking")
      ]);
      setStats({
        flashcards: f.data.length,
        listening: l.data.length,
        speaking: s.data.length
      });
    } catch (err) {
      console.error(err);
    }
  };

  const fetchRecentItems = async () => {
    try {
      const [f, l, s] = await Promise.all([
        api.get("/learning/practice/flashcards"),
        api.get("/learning/practice/listening"),
        api.get("/learning/practice/speaking")
      ]);
      const all = [
        ...f.data.map((x: any) => ({ ...x, _type: 'Flashcards' })),
        ...l.data.map((x: any) => ({ ...x, _type: "Sprints d'écoute" })),
        ...s.data.map((x: any) => ({ ...x, _type: "Ateliers d'expression" }))
      ].sort((a, b) => (b.id || 0) - (a.id || 0)).slice(0, 5);
      setRecentItems(all);
    } catch (err) {
      console.error(err);
    }
  };

  const fetchModuleData = async () => {
    setLoading(true);
    try {
      let endpoint = "";
      if (activeModule === "Flashcards") endpoint = "/learning/practice/flashcards";
      else if (activeModule === "Sprints d'écoute") endpoint = "/learning/practice/listening";
      else if (activeModule === "Ateliers d'expression") endpoint = "/learning/practice/speaking";
      
      const response = await api.get(endpoint);
      setData(response.data);
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  const handleDelete = (id: number) => {
    setConfirmConfig({
      isOpen: true,
      title: "Supprimer ce contenu ?",
      message: "Cette action est irréversible.",
      onConfirm: async () => {
        setConfirmConfig(prev => ({ ...prev, loading: true }));
        try {
          let endpoint = "";
          if (activeModule === "Flashcards") endpoint = "/learning/practice/flashcards";
          else if (activeModule === "Sprints d'écoute") endpoint = "/learning/practice/listening";
          else if (activeModule === "Ateliers d'expression") endpoint = "/learning/practice/speaking";

          await api.delete(`${endpoint}/${id}`);
          setData(data.filter(item => item.id !== id));
          fetchGlobalStats();
          toast.success("Supprimé avec succès");
        } catch (err) {
          toast.error("Erreur lors de la suppression");
        } finally {
          setConfirmConfig({ isOpen: false, title: "", message: "", onConfirm: () => {} });
        }
      }
    });
  };

  if (activeModule) {
    return (
      <div className="space-y-8 pb-10">
        <header className="flex justify-between items-center">
          <div className="flex items-center gap-4">
            <button 
              onClick={() => setActiveModule(null)}
              className="w-10 h-10 rounded-full bg-white border border-[#2E7300]/10 flex items-center justify-center hover:bg-gray-50 transition-colors"
            >
              <ArrowLeft size={20} className="text-[#2E7300]" />
            </button>
            <div>
              <h1 className="text-3xl font-bold tracking-tight">{activeModule}</h1>
              <p className="opacity-60 mt-1 text-sm font-medium">Gérez le contenu de ce module.</p>
            </div>
          </div>
          <button 
            className="bg-[#84FB42] text-[#2E7300] px-5 py-2.5 rounded-2xl text-sm font-bold bento-shadow flex items-center gap-2 hover:brightness-105 transition-all"
            onClick={() => setIsAddContentOpen(true)}
          >
            <Plus size={16} />
            Ajouter du contenu
          </button>
        </header>

        <div className="glass rounded-[32px] p-8 bento-shadow flex flex-col border border-[#2E7300]/10">
          {loading ? (
             <div className="p-8 text-center font-bold">Chargement...</div>
          ) : (
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              {data.map((item, idx) => (
                <div key={item.id || idx} className="flex items-center gap-4 p-5 rounded-2xl bg-white border border-[#2E7300]/5 hover:border-[#2E7300]/20 transition-all group shadow-sm hover:shadow-md">
                  <div className="w-12 h-12 rounded-xl bg-[#FBFFE2] flex items-center justify-center text-[#2E7300] shrink-0">
                    {activeModule?.includes('Flashcards') ? <Layers size={24} /> : activeModule?.includes('Sprints') ? <Headphones size={24} /> : <MessageCircle size={24} />}
                  </div>
                  <div className="flex-1 min-w-0">
                    <h4 className="font-bold truncate">
                      {activeModule === "Flashcards" ? `${item.word} → ${item.translation}` : item.text_to_speak || item.transcript || "Sans titre"}
                    </h4>
                    <p className="text-xs opacity-50 mt-1 line-clamp-1 italic">
                      {activeModule === "Flashcards" ? (item.example || "Pas d'exemple") : (item.translation || "Pas de traduction")}
                    </p>
                  </div>
                  <div className="flex gap-2 opacity-0 group-hover:opacity-100 transition-opacity">
                    <button 
                      onClick={() => setEditingItem(item)}
                      className="p-2 hover:bg-gray-50 rounded-lg text-brand-primary"
                    >
                      <Plus size={16} className="rotate-0" />
                    </button>
                    <button 
                      onClick={() => handleDelete(item.id)}
                      className="p-2 hover:bg-red-50 rounded-lg text-red-500"
                    >
                      <Plus size={16} className="rotate-45" />
                    </button>
                  </div>
                </div>
              ))}
              {data.length === 0 && <div className="p-8 text-center opacity-40 italic col-span-full">Aucun contenu trouvé pour ce module.</div>}
            </div>
          )}
        </div>

        {(isAddContentOpen || editingItem) && (
          <AddContentModal 
            moduleName={activeModule} 
            initialData={editingItem}
            levels={levels}
            onClose={() => {
              setIsAddContentOpen(false);
              setEditingItem(null);
            }} 
            onSave={(newItem) => {
              if (editingItem) {
                setData(data.map(i => i.id === newItem.id ? newItem : i));
              } else {
                setData([newItem, ...data]);
              }
              fetchGlobalStats();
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

  return (
    <div className="space-y-8 pb-10">
      <header className="flex justify-between items-center">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Practice Hub</h1>
          <p className="opacity-60 mt-1 text-sm font-medium">Gestion du contenu de pratique libre et exercices spécifiques.</p>
        </div>
      </header>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        {[
          { 
            title: "Flashcards", 
            desc: "Listes de vocabulaire et SRS",
            icon: Layers,
            color: "bg-[#FF6B6B]",
            stats: `${stats.flashcards} mots`
          },
          { 
            title: "Sprints d'écoute", 
            desc: "Audio et transcriptions",
            icon: Headphones,
            color: "bg-[#4ECDC4]",
            stats: `${stats.listening} audios`
          },
          { 
            title: "Ateliers d'expression", 
            desc: "Prononciation et IA",
            icon: MessageCircle,
            color: "bg-[#45B7D1]",
            stats: `${stats.speaking} scénarios`
          }
        ].map((module, idx) => (
          <div 
            key={idx} 
            onClick={() => setActiveModule(module.title)}
            className="glass p-8 rounded-[32px] bento-shadow flex flex-col border border-[#2E7300]/10 hover:-translate-y-1 transition-transform cursor-pointer group"
          >
            <div className={`w-14 h-14 rounded-2xl flex items-center justify-center text-white shadow-lg mb-6 ${module.color}`}>
              <module.icon size={28} />
            </div>
            <h3 className="text-xl font-bold mb-2">{module.title}</h3>
            <p className="opacity-60 text-sm font-medium mb-6">{module.desc}</p>
            
            <div className="flex items-center justify-between mt-auto">
              <span className="bg-white border border-gray-100 px-3 py-1 rounded-lg text-xs font-bold shadow-sm">{module.stats}</span>
              <div className="w-8 h-8 rounded-full bg-[#84FB42]/20 text-[#2E7300] flex items-center justify-center group-hover:bg-[#84FB42] group-hover:text-[#2E7300] transition-colors">
                <ArrowRight size={16} />
              </div>
            </div>
          </div>
        ))}
      </div>

      <div className="glass rounded-[32px] p-8 bento-shadow flex flex-col border border-[#2E7300]/10 mt-8">
        <div className="flex justify-between items-center mb-6">
          <h2 className="text-xl font-bold">Derniers ajouts</h2>
          <button className="text-xs font-bold text-[#2E7300] underline" onClick={() => fetchRecentItems()}>Actualiser</button>
        </div>
        
        <div className="space-y-4">
          {recentItems.length > 0 ? recentItems.map((item, idx) => (
            <div key={idx} className="flex items-center gap-4 p-4 rounded-2xl bg-white border border-[#2E7300]/5 hover:border-[#2E7300]/20 transition-colors group">
              <div className="w-12 h-12 rounded-xl bg-[#FBFFE2] flex items-center justify-center text-[#2E7300]">
                {item._type.includes('Flashcards') ? <Layers size={24} /> : item._type.includes('Sprints') ? <Headphones size={24} /> : <MessageCircle size={24} />}
              </div>
              <div className="flex-1">
                <h4 className="font-bold">{item.word || item.text_to_speak || item.transcript || "Sans titre"}</h4>
                <p className="text-xs opacity-50 mt-1">{item._type} • Niveau {item.difficulty || 'Normal'}</p>
              </div>
              <button 
                onClick={() => {
                  setActiveModule(item._type);
                  setEditingItem(item);
                }}
                className="px-4 py-2 bg-white text-xs font-bold rounded-xl border border-[#2E7300]/10 shadow-sm opacity-0 group-hover:opacity-100 transition-opacity"
              >
                Éditer
              </button>
            </div>
          )) : (
            <div className="p-8 text-center opacity-40 italic">Aucun ajout récent.</div>
          )}
        </div>
      </div>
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