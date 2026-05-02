import { useState, useEffect } from "react";
import api from "../lib/api";
import { Plus, Globe, Edit3, Trash2, CheckCircle2, XCircle, Award } from "lucide-react";
import { cn } from "../lib/utils";
import ImageUpload from "../components/ImageUpload";
import { toast } from "sonner";
import ConfirmModal from "../components/ConfirmModal";

function LanguageModal({ language, onClose, onSave }: { language?: any, onClose: () => void, onSave: (data: any) => void }) {
  const [name, setName] = useState(language?.name || "");
  const [code, setCode] = useState(language?.code || "");
  const [flagUrl, setFlagUrl] = useState(language?.flag_url || "");
  const [isActive, setIsActive] = useState(language ? language.is_active : true);
  const [loading, setLoading] = useState(false);

  const handleSave = async () => {
    if (!name || !code) {
      toast.error("Nom et code requis");
      return;
    }
    setLoading(true);
    try {
      let response;
      if (language?.id) {
        response = await api.put(`/learning/languages/${language.id}`, { name, code, flag_url: flagUrl, is_active: isActive });
      } else {
        response = await api.post("/learning/languages", { name, code, flag_url: flagUrl, is_active: isActive, order: 0 });
      }
      onSave(response.data);
      onClose();
      toast.success("Langue enregistrée !");
    } catch (err) {
      console.error(err);
      toast.error("Erreur lors de la sauvegarde");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="fixed inset-0 bg-brand-text/20 backdrop-blur-sm z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-[32px] w-full max-w-md overflow-visible shadow-2xl flex flex-col relative">
        <div className="p-6 border-b border-gray-100 flex justify-between items-center bg-gray-50/50">
          <h2 className="text-2xl font-display font-bold text-brand-text">
            {language ? "Modifier la Langue" : "Ajouter une Langue"}
          </h2>
          <button onClick={onClose} className="p-2 hover:bg-gray-200 rounded-full transition-colors text-gray-500">
            <Plus size={24} className="rotate-45" />
          </button>
        </div>
        <div className="p-6 space-y-4">
          <div>
            <label className="block text-sm font-semibold text-brand-text/70 mb-2">Nom de la langue</label>
            <input 
              type="text" 
              value={name}
              onChange={(e) => setName(e.target.value)}
              placeholder="Ex: Anglais, Espagnol..."
              className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-brand-primary/50 transition-all font-medium" 
            />
          </div>
          <div>
            <label className="block text-sm font-semibold text-brand-text/70 mb-2">Code ISO (2 lettres)</label>
            <input 
              type="text" 
              value={code}
              onChange={(e) => setCode(e.target.value)}
              placeholder="Ex: en, es, fr..."
              maxLength={2}
              className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-brand-primary/50 transition-all font-medium uppercase" 
            />
          </div>
          <ImageUpload 
            value={flagUrl} 
            onChange={setFlagUrl} 
            label="Drapeau (URL ou Upload)" 
          />
          <div className="flex items-center gap-3 py-2">
            <input 
              type="checkbox" 
              id="isActive"
              checked={isActive}
              onChange={(e) => setIsActive(e.target.checked)}
              className="w-5 h-5 rounded-md accent-brand-primary"
            />
            <label htmlFor="isActive" className="text-sm font-semibold text-brand-text/70 cursor-pointer select-none">Langue activée</label>
          </div>
        </div>
        <div className="p-6 border-t border-gray-100 bg-gray-50 flex justify-end gap-3">
          <button onClick={onClose} className="px-6 py-3 rounded-xl font-semibold text-gray-600 hover:bg-gray-200 transition-colors">Annuler</button>
          <button 
            onClick={handleSave}
            disabled={loading}
            className="px-6 py-3 rounded-xl font-semibold bg-brand-primary text-white shadow-lg shadow-brand-primary/30 hover:bg-brand-primary/90 transition-colors disabled:opacity-50"
          >
            {loading ? "CHARGEMENT..." : "ENREGISTRER"}
          </button>
        </div>
      </div>
    </div>
  );
}

function LevelModal({ level, onClose, onSave }: { level?: any, onClose: () => void, onSave: (data: any) => void }) {
  const [name, setName] = useState(level?.name || "");
  const [code, setCode] = useState(level?.code || "");
  const [order, setOrder] = useState(level?.order || 0);
  const [loading, setLoading] = useState(false);

  const handleSave = async () => {
    if (!name || !code) {
      toast.error("Nom et code requis");
      return;
    }
    setLoading(true);
    try {
      let response;
      if (level?.id) {
        response = await api.put(`/learning/levels/${level.id}`, { name, code, order });
      } else {
        response = await api.post("/learning/levels", { name, code, order });
      }
      onSave(response.data);
      onClose();
      toast.success("Niveau enregistré !");
    } catch (err) {
      console.error(err);
      toast.error("Erreur lors de la sauvegarde");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="fixed inset-0 bg-brand-text/20 backdrop-blur-sm z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-[32px] w-full max-w-md overflow-visible shadow-2xl flex flex-col relative">
        <div className="p-6 border-b border-gray-100 flex justify-between items-center bg-gray-50/50">
          <h2 className="text-2xl font-display font-bold text-brand-text">
            {level ? "Modifier le Niveau" : "Ajouter un Niveau"}
          </h2>
          <button onClick={onClose} className="p-2 hover:bg-gray-200 rounded-full transition-colors text-gray-500">
            <Plus size={24} className="rotate-45" />
          </button>
        </div>
        <div className="p-6 space-y-4">
          <div>
            <label className="block text-sm font-semibold text-brand-text/70 mb-2">Code du niveau (ex: a1, b2)</label>
            <input 
              type="text" 
              value={code}
              onChange={(e) => setCode(e.target.value.toLowerCase())}
              placeholder="Ex: a1"
              className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-brand-primary/50 transition-all font-medium" 
            />
          </div>
          <div>
            <label className="block text-sm font-semibold text-brand-text/70 mb-2">Nom affiché</label>
            <input 
              type="text" 
              value={name}
              onChange={(e) => setName(e.target.value)}
              placeholder="Ex: Débutant"
              className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-brand-primary/50 transition-all font-medium" 
            />
          </div>
          <div>
            <label className="block text-sm font-semibold text-brand-text/70 mb-2">Ordre d'affichage</label>
            <input 
              type="number" 
              value={order}
              onChange={(e) => setOrder(parseInt(e.target.value))}
              className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-brand-primary/50 transition-all font-medium" 
            />
          </div>
        </div>
        <div className="p-6 border-t border-gray-100 bg-gray-50 flex justify-end gap-3">
          <button onClick={onClose} className="px-6 py-3 rounded-xl font-semibold text-gray-600 hover:bg-gray-200 transition-colors">Annuler</button>
          <button 
            onClick={handleSave}
            disabled={loading}
            className="px-6 py-3 rounded-xl font-semibold bg-[#84FB42] text-[#2E7300] shadow-lg hover:brightness-105 transition-all disabled:opacity-50"
          >
            {loading ? "CHARGEMENT..." : "ENREGISTRER"}
          </button>
        </div>
      </div>
    </div>
  );
}

export default function Settings() {
  const [languages, setLanguages] = useState<any[]>([]);
  const [levels, setLevels] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [editingLanguage, setEditingLanguage] = useState<any>(null);
  const [editingLevel, setEditingLevel] = useState<any>(null);
  const [isAddLangOpen, setIsAddLangOpen] = useState(false);
  const [isAddLevelOpen, setIsAddLevelOpen] = useState(false);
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
    fetchData();
  }, []);

  const fetchData = async () => {
    setLoading(true);
    try {
      const [langRes, levelRes] = await Promise.all([
        api.get("/learning/languages"),
        api.get("/learning/levels")
      ]);
      setLanguages(langRes.data);
      setLevels(levelRes.data);
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  const handleDeleteLanguage = (id: number) => {
    setConfirmConfig({
      isOpen: true,
      title: "Supprimer la langue ?",
      message: "Cette action supprimera également toutes les sections et leçons associées. Cette action est irréversible.",
      onConfirm: async () => {
        setConfirmConfig(prev => ({ ...prev, loading: true }));
        try {
          await api.delete(`/learning/languages/${id}`);
          setLanguages(languages.filter(l => l.id !== id));
          toast.success("Langue supprimée");
        } catch (err) {
          toast.error("Erreur lors de la suppression");
        } finally {
          setConfirmConfig({ isOpen: false, title: "", message: "", onConfirm: () => {} });
        }
      }
    });
  };

  const handleDeleteLevel = (id: number) => {
    setConfirmConfig({
      isOpen: true,
      title: "Supprimer le niveau ?",
      message: "Cette action supprimera également toutes les sections associées. Cette action est irréversible.",
      onConfirm: async () => {
        setConfirmConfig(prev => ({ ...prev, loading: true }));
        try {
          await api.delete(`/learning/levels/${id}`);
          setLevels(levels.filter(l => l.id !== id));
          toast.success("Niveau supprimé");
        } catch (err) {
          toast.error("Erreur lors de la suppression");
        } finally {
          setConfirmConfig({ isOpen: false, title: "", message: "", onConfirm: () => {} });
        }
      }
    });
  };

  return (
    <div className="space-y-12 pb-10">
      <header>
        <h1 className="text-3xl font-bold tracking-tight">Paramètres Globaux</h1>
        <p className="opacity-60 mt-1 text-sm font-medium">Configurez les fondations de l'expérience d'apprentissage.</p>
      </header>

      {/* --- LANGUES --- */}
      <section className="glass rounded-[32px] p-8 bento-shadow border border-[#2E7300]/10">
        <div className="flex justify-between items-center mb-8">
          <h2 className="text-xl font-bold flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-[#FBFFE2] flex items-center justify-center text-[#2E7300]">
              <Globe size={20} />
            </div>
            Langues d'apprentissage
          </h2>
          <button 
            onClick={() => setIsAddLangOpen(true)}
            className="bg-[#84FB42] text-[#2E7300] px-4 py-2 rounded-xl text-xs font-bold hover:brightness-105 transition-all flex items-center gap-2"
          >
            <Plus size={14} />
            Ajouter
          </button>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          {languages.map((lang) => (
            <div key={lang.id} className="bg-white p-4 rounded-2xl border border-gray-100 flex items-center gap-4 group">
              <div className="w-12 h-10 bg-gray-50 rounded-lg overflow-hidden border border-gray-100">
                 <img 
                  src={lang.flag_url?.startsWith('http') ? lang.flag_url : `https://raw.githubusercontent.com/lipis/flag-icons/main/flags/4x3/${lang.code.toLowerCase()}.svg`} 
                  alt={lang.name} 
                  className="w-full h-full object-cover" 
                />
              </div>
              <div className="flex-1 min-w-0">
                <p className="font-bold truncate text-sm">{lang.name}</p>
                <p className="text-[10px] font-black uppercase opacity-40 tracking-widest">{lang.code}</p>
              </div>
              <div className="flex gap-1 opacity-0 group-hover:opacity-100 transition-opacity">
                <button onClick={() => setEditingLanguage(lang)} className="p-2 hover:bg-gray-50 rounded-lg text-gray-400 hover:text-brand-primary"><Edit3 size={14} /></button>
                <button onClick={() => handleDeleteLanguage(lang.id)} className="p-2 hover:bg-red-50 rounded-lg text-gray-400 hover:text-red-500"><Trash2 size={14} /></button>
              </div>
            </div>
          ))}
        </div>
      </section>

      {/* --- NIVEAUX --- */}
      <section className="glass rounded-[32px] p-8 bento-shadow border border-[#2E7300]/10">
        <div className="flex justify-between items-center mb-8">
          <h2 className="text-xl font-bold flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-[#FBFFE2] flex items-center justify-center text-[#2E7300]">
              <Award size={20} />
            </div>
            Niveaux de compétence
          </h2>
          <button 
            onClick={() => setIsAddLevelOpen(true)}
            className="bg-[#84FB42] text-[#2E7300] px-4 py-2 rounded-xl text-xs font-bold hover:brightness-105 transition-all flex items-center gap-2"
          >
            <Plus size={14} />
            Ajouter
          </button>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
          {levels.map((lvl) => (
            <div key={lvl.id} className="bg-white p-4 rounded-2xl border border-gray-100 flex items-center gap-4 group">
              <div className="w-10 h-10 rounded-xl bg-brand-primary/5 text-brand-primary flex items-center justify-center font-black text-xs uppercase">
                {lvl.code}
              </div>
              <div className="flex-1 min-w-0">
                <p className="font-bold truncate text-sm">{lvl.name}</p>
                <p className="text-[10px] font-medium opacity-40 italic">Ordre: {lvl.order}</p>
              </div>
              <div className="flex gap-1 opacity-0 group-hover:opacity-100 transition-opacity">
                <button onClick={() => setEditingLevel(lvl)} className="p-2 hover:bg-gray-50 rounded-lg text-gray-400 hover:text-brand-primary"><Edit3 size={14} /></button>
                <button onClick={() => handleDeleteLevel(lvl.id)} className="p-2 hover:bg-red-50 rounded-lg text-gray-400 hover:text-red-500"><Trash2 size={14} /></button>
              </div>
            </div>
          ))}
        </div>
      </section>

      {(isAddLangOpen || editingLanguage) && (
        <LanguageModal 
          language={editingLanguage} 
          onClose={() => { setIsAddLangOpen(false); setEditingLanguage(null); }} 
          onSave={(lang) => {
            if (editingLanguage) setLanguages(languages.map(l => l.id === lang.id ? lang : l));
            else setLanguages([...languages, lang]);
          }}
        />
      )}

      {(isAddLevelOpen || editingLevel) && (
        <LevelModal 
          level={editingLevel} 
          onClose={() => { setIsAddLevelOpen(false); setEditingLevel(null); }} 
          onSave={(lvl) => {
            if (editingLevel) setLevels(levels.map(l => l.id === lvl.id ? lvl : l).sort((a,b) => a.order - b.order));
            else setLevels([...levels, lvl].sort((a,b) => a.order - b.order));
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
