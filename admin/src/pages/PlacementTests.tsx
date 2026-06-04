import { useState, useEffect } from "react";
import api from "../lib/api";
import { Plus, Edit3, Trash2, CheckCircle2, AlertCircle, Save, Layers, Target, Image as ImageIcon, Type, Mic, FileText, HelpCircle, X, MessageCircle } from "lucide-react";
import { cn } from "../lib/utils";
import Select from "../components/Select";
import { toast } from "sonner";
import MediaUpload from "../components/MediaUpload";

function ExerciseBuilderModal({ testId, initialData, onClose, onSave }: { testId: number, initialData?: any, onClose: () => void, onSave: (ex: any) => void }) {
  const [type, setType] = useState(initialData?.type || 'IMAGE_SELECT');
  const [question, setQuestion] = useState(initialData?.question || '');
  const [correctAnswer, setCorrectAnswer] = useState(initialData?.correct_answer || '');
  const [options, setOptions] = useState<any[]>(initialData?.options || []);
  const [translation, setTranslation] = useState(initialData?.options?.translation || '');
  const [audioUrl, setAudioUrl] = useState(initialData?.audio_url || '');
  const [imageUrl, setImageUrl] = useState(initialData?.image_url || '');
  const [loading, setLoading] = useState(false);

  const addOption = () => setOptions([...options, { text: '', image_url: '' }]);
  const updateOption = (index: number, field: string, value: string) => {
    const newOptions = [...options];
    newOptions[index][field] = value;
    setOptions(newOptions);
  };
  const removeOption = (index: number) => setOptions(options.filter((_, i) => i !== index));

  const handleSave = async () => {
    setLoading(true);
    try {
      const payload: any = {
        placement_test_id: testId,
        type,
        question,
        correct_answer: correctAnswer,
        audio_url: audioUrl,
        image_url: imageUrl,
        order: initialData?.order || 0,
      };

      if (type === 'IMAGE_SELECT') {
        payload.options = options;
      } else if (type === 'SPEAK') {
        payload.correct_answer = question;
        payload.options = { translation }; 
      }

      let response;
      if (initialData?.id) {
        response = await api.put(`/learning/placement-tests/exercises/${initialData.id}`, payload);
      } else {
        response = await api.post(`/learning/placement-tests/${testId}/exercises`, payload);
      }
      onSave(response.data);
      onClose();
      toast.success("Exercice enregistré !");
    } catch (err) {
      console.error(err);
      toast.error("Erreur lors de l'enregistrement");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="fixed inset-0 bg-brand-text/40 backdrop-blur-md z-50 flex items-center justify-center p-4 overflow-y-auto">
      <div className="bg-white rounded-[32px] w-full max-w-2xl shadow-2xl flex flex-col my-8">
        <div className="p-8 border-b border-gray-100 flex justify-between items-center">
          <div>
            <h2 className="text-2xl font-display font-bold text-brand-text">Éditeur d'Exercice</h2>
            <p className="text-sm opacity-50 font-medium">Configurez votre question et ses réponses.</p>
          </div>
          <button onClick={onClose} className="p-2 hover:bg-gray-100 rounded-full transition-colors">
            <X size={24} />
          </button>
        </div>

        <div className="p-8 space-y-8 max-h-[70vh] overflow-y-auto custom-scrollbar">
          <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
            {[
              { id: 'IMAGE_SELECT', label: 'Image Select', icon: ImageIcon },
              { id: 'TRANSLATE', label: 'Traduction', icon: Type },
              { id: 'LISTEN', label: 'Écoute', icon: Mic },
              { id: 'SPEAK', label: 'Expression', icon: MessageCircle }
            ].map(t => (
              <button
                key={t.id}
                onClick={() => setType(t.id)}
                className={cn(
                  "p-4 rounded-2xl border-2 flex flex-col items-center gap-2 transition-all",
                  type === t.id ? "border-brand-primary bg-brand-primary/5 text-brand-primary" : "border-gray-100 hover:border-gray-200"
                )}
              >
                <t.icon size={20} />
                <span className="text-[10px] font-bold uppercase tracking-wider">{t.label}</span>
              </button>
            ))}
          </div>

          <div className="space-y-6">
            <div>
              <label className="block text-sm font-bold text-brand-text mb-2">Question / Phrase</label>
              <textarea 
                value={question}
                onChange={e => setQuestion(e.target.value)}
                className="w-full bg-gray-50 border border-gray-200 rounded-2xl px-5 py-4 focus:outline-none focus:ring-2 focus:ring-brand-primary/20 min-h-[100px]"
                placeholder="Ex: Quelle image correspond à 'The dog'?"
              />
            </div>

            {type === 'IMAGE_SELECT' && (
              <div className="space-y-4">
                <div className="flex justify-between items-center">
                  <label className="text-sm font-bold text-brand-text">Options de réponse</label>
                  <button onClick={addOption} className="text-xs font-bold text-brand-primary flex items-center gap-1">
                    <Plus size={14} /> Ajouter une option
                  </button>
                </div>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                  {options.map((opt, idx) => (
                    <div key={idx} className="p-4 rounded-2xl border border-gray-100 space-y-3 relative">
                      <button onClick={() => removeOption(idx)} className="absolute top-2 right-2 p-1 text-red-300 hover:text-red-500">
                        <Trash2 size={14} />
                      </button>
                      <input 
                        value={opt.text}
                        onChange={e => updateOption(idx, 'text', e.target.value)}
                        className="w-full text-xs font-bold bg-transparent border-b border-gray-100 pb-1"
                        placeholder="Texte de l'option"
                      />
                      <MediaUpload 
                        value={opt.image_url}
                        onChange={url => updateOption(idx, 'image_url', url)}
                      />
                      <label className="flex items-center gap-2 cursor-pointer">
                        <input 
                          type="radio" 
                          name="correct_choice"
                          checked={correctAnswer === opt.text}
                          onChange={() => setCorrectAnswer(opt.text)}
                          className="text-brand-primary"
                        />
                        <span className="text-[10px] font-bold uppercase">Bonne réponse</span>
                      </label>
                    </div>
                  ))}
                </div>
              </div>
            )}

            {type === 'SPEAK' && (
              <div>
                <label className="block text-sm font-bold text-brand-text mb-2">Traduction (indice)</label>
                <input 
                  value={translation}
                  onChange={e => setTranslation(e.target.value)}
                  className="w-full bg-gray-50 border border-gray-200 rounded-2xl px-5 py-4"
                  placeholder="Ex: Le chien"
                />
              </div>
            )}

            {(type === 'TRANSLATE' || type === 'LISTEN') && (
              <div>
                <label className="block text-sm font-bold text-brand-text mb-2">Réponse attendue</label>
                <input 
                  value={correctAnswer}
                  onChange={e => setCorrectAnswer(e.target.value)}
                  className="w-full bg-gray-50 border border-gray-200 rounded-2xl px-5 py-4"
                />
              </div>
            )}

            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-brand-text mb-2">Fichier Audio (Optionnel)</label>
                <MediaUpload 
                  value={audioUrl}
                  onChange={setAudioUrl}
                  type="audio"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-brand-text mb-2">Image de l'exercice (Optionnel)</label>
                <MediaUpload 
                  value={imageUrl}
                  onChange={setImageUrl}
                  type="image"
                />
              </div>
            </div>
          </div>
        </div>

        <div className="p-8 bg-gray-50 border-t border-gray-100 rounded-b-[32px] flex justify-end gap-3">
          <button onClick={onClose} className="px-8 py-4 rounded-2xl font-bold text-gray-500 hover:bg-gray-200 transition-all">Annuler</button>
          <button 
            onClick={handleSave}
            disabled={loading}
            className="bg-brand-primary text-white px-10 py-4 rounded-2xl font-bold shadow-lg shadow-brand-primary/20 hover:brightness-110 transition-all disabled:opacity-50"
          >
            {loading ? "Enregistrement..." : "Enregistrer"}
          </button>
        </div>
      </div>
    </div>
  );
}

function ScoreRangeModal({ range, levels, onClose, onSave }: { range?: any, levels: any[], onClose: () => void, onSave: (data: any) => void }) {
  const [minScore, setMinScore] = useState(range?.min_score_percent || 0);
  const [maxScore, setMaxScore] = useState(range?.max_score_percent || 0);
  const [levelId, setLevelId] = useState(range?.level_id || (levels.length > 0 ? levels[0].id : ""));

  const handleSave = () => {
    onSave({ min_score_percent: parseFloat(minScore), max_score_percent: parseFloat(maxScore), level_id: parseInt(levelId) });
    onClose();
  };

  return (
    <div className="fixed inset-0 bg-brand-text/20 backdrop-blur-sm z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-[32px] w-full max-w-md shadow-2xl flex flex-col relative overflow-visible">
        <div className="p-6 border-b border-gray-100 flex justify-between items-center bg-gray-50/50">
          <h2 className="text-2xl font-display font-bold text-brand-text">Configuration du Palier</h2>
          <button onClick={onClose} className="p-2 hover:bg-gray-200 rounded-full transition-colors text-gray-500">
            <Plus size={24} className="rotate-45" />
          </button>
        </div>
        <div className="p-6 space-y-4">
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-sm font-semibold text-brand-text/70 mb-2">Score Min (%)</label>
              <input type="number" value={minScore} onChange={e => setMinScore(e.target.value)} className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3" />
            </div>
            <div>
              <label className="block text-sm font-semibold text-brand-text/70 mb-2">Score Max (%)</label>
              <input type="number" value={maxScore} onChange={e => setMaxScore(e.target.value)} className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3" />
            </div>
          </div>
          <div>
            <label className="block text-sm font-semibold text-brand-text/70 mb-2">Niveau Attribué</label>
            <Select 
              options={levels.map(l => ({ value: l.id.toString(), label: l.code.toUpperCase() }))} 
              value={levelId?.toString() || ""} 
              onChange={(val) => setLevelId(parseInt(val))} 
            />
          </div>
        </div>
        <div className="p-6 border-t border-gray-100 bg-gray-50 flex justify-end gap-3">
          <button onClick={onClose} className="px-6 py-3 rounded-xl font-semibold text-gray-600 hover:bg-gray-200">Annuler</button>
          <button onClick={handleSave} className="px-6 py-3 rounded-xl font-semibold bg-brand-primary text-white shadow-lg">Enregistrer</button>
        </div>
      </div>
    </div>
  );
}

export default function PlacementTests() {
  const [languages, setLanguages] = useState<any[]>([]);
  const [levels, setLevels] = useState<any[]>([]);
  const [selectedLanguage, setSelectedLanguage] = useState<any>(null);
  const [test, setTest] = useState<any>(null);
  const [loading, setLoading] = useState(true);
  const [editingRange, setEditingRange] = useState<any>(null);
  const [editingExercise, setEditingExercise] = useState<any>(null);
  const [isExerciseModalOpen, setIsExerciseModalOpen] = useState(false);

  useEffect(() => {
    fetchInitialData();
  }, []);

  useEffect(() => {
    if (selectedLanguage) fetchTest();
  }, [selectedLanguage]);

  const fetchInitialData = async () => {
    try {
      const [langRes, levelRes] = await Promise.all([
        api.get("/learning/languages"),
        api.get("/learning/levels")
      ]);
      setLanguages(langRes.data);
      setLevels(levelRes.data);
      if (langRes.data.length > 0) setSelectedLanguage(langRes.data[0].id);
    } catch (err) {
      console.error(err);
    }
  };

  const fetchTest = async () => {
    setLoading(true);
    try {
      const response = await api.get(`/learning/placement-tests/${selectedLanguage}`);
      setTest(response.data);
    } catch (err) {
      setTest(null);
    } finally {
      setLoading(false);
    }
  };

  const handleCreateTest = async () => {
    try {
      const response = await api.post("/learning/placement-tests", {
        language_id: selectedLanguage,
        title: `Test de placement ${languages.find(l => l.id === selectedLanguage)?.name}`,
        is_active: true
      });
      setTest(response.data);
      toast.success("Test de placement créé !");
    } catch (err) {
      toast.error("Erreur lors de la création du test");
    }
  };

  const handleDeleteRange = async (rangeId: number) => {
    if (window.confirm("Êtes-vous sûr de vouloir supprimer ce palier ?")) {
      try {
        await api.delete(`/learning/placement-tests/ranges/${rangeId}`);
        toast.success("Palier supprimé");
        fetchTest();
      } catch (err) {
        toast.error("Erreur lors de la suppression");
      }
    }
  };

  const handleDeleteExercise = async (exerciseId: number) => {
    if (window.confirm("Supprimer cet exercice du test ?")) {
      try {
        await api.delete(`/learning/placement-tests/exercises/${exerciseId}`);
        toast.success("Exercice supprimé");
        fetchTest();
      } catch (err) {
        toast.error("Erreur lors de la suppression");
      }
    }
  };

  return (
    <div className="space-y-8 pb-10">
      <header className="flex flex-col md:flex-row md:items-end justify-between gap-6">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Tests de Placement</h1>
          <p className="opacity-60 mt-1 text-sm font-medium">Configurez les tests pour évaluer le niveau des nouveaux utilisateurs.</p>
          <div className="mt-4 w-64">
            <Select 
              options={languages.map(l => ({ value: l.id.toString(), label: l.name }))} 
              value={selectedLanguage?.toString() || ""} 
              onChange={(val) => setSelectedLanguage(parseInt(val))} 
            />
          </div>
        </div>
      </header>

      {loading ? (
        <div className="p-20 text-center">Chargement...</div>
      ) : !test ? (
        <div className="glass rounded-[32px] p-20 text-center flex flex-col items-center gap-4 border border-dashed border-[#2E7300]/20">
          <div className="w-16 h-16 bg-brand-primary/5 rounded-full flex items-center justify-center text-brand-primary/30">
            <Target size={32} />
          </div>
          <p className="font-bold text-brand-text">Aucun test de placement pour cette langue</p>
          <button 
            onClick={handleCreateTest}
            className="bg-brand-primary text-white px-6 py-3 rounded-2xl font-bold shadow-lg"
          >
            Créer le test de placement
          </button>
        </div>
      ) : (
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
          {/* Section Paliers de Score */}
          <section className="glass rounded-[32px] p-8 bento-shadow border border-[#2E7300]/10">
            <div className="flex justify-between items-center mb-6">
              <h2 className="text-xl font-bold flex items-center gap-3">
                <Target className="text-brand-primary" />
                Paliers de Score
              </h2>
              <button 
                onClick={() => setEditingRange({})}
                className="text-brand-primary hover:bg-brand-primary/5 p-2 rounded-full transition-colors"
              >
                <Plus size={20} />
              </button>
            </div>
            <div className="space-y-3">
              {test.score_ranges?.length === 0 && <p className="text-sm opacity-40 text-center py-4">Aucun palier configuré.</p>}
              {test.score_ranges?.map((range: any) => (
                <div key={range.id} className="flex items-center justify-between p-4 bg-white rounded-2xl border border-gray-100 group">
                  <div>
                    <span className="font-bold text-brand-primary">{range.min_score_percent}% - {range.max_score_percent}%</span>
                    <span className="mx-3 text-gray-300">→</span>
                    <span className="font-black uppercase text-sm bg-gray-50 px-2 py-1 rounded-lg">
                      {levels.find(l => l.id === range.level_id)?.code}
                    </span>
                  </div>
                  <div className="flex gap-1 opacity-0 group-hover:opacity-100 transition-opacity">
                    <button 
                      onClick={() => setEditingRange(range)}
                      className="p-2 hover:bg-gray-50 rounded-lg text-gray-400 hover:text-brand-primary"
                    >
                      <Edit3 size={14} />
                    </button>
                    <button 
                      onClick={() => handleDeleteRange(range.id)}
                      className="p-2 hover:bg-red-50 rounded-lg text-gray-400 hover:text-red-500"
                    >
                      <Trash2 size={14} />
                    </button>
                  </div>
                </div>
              ))}
            </div>
          </section>

          {/* Section Exercices du Test */}
          <section className="glass rounded-[32px] p-8 bento-shadow border border-[#2E7300]/10">
            <div className="flex justify-between items-center mb-6">
              <h2 className="text-xl font-bold flex items-center gap-3">
                <Layers className="text-brand-primary" />
                Questions du Test ({test.exercises?.length || 0})
              </h2>
              <button 
                onClick={() => setIsExerciseModalOpen(true)}
                className="bg-[#84FB42] text-[#2E7300] px-4 py-2 rounded-xl text-xs font-bold hover:brightness-105 transition-all flex items-center gap-2"
              >
                <Plus size={14} /> Gérer les exercices
              </button>
            </div>
            <div className="space-y-3">
              {test.exercises?.length === 0 && <p className="text-sm opacity-40 text-center py-4">Aucune question configurée.</p>}
              {test.exercises?.map((ex: any) => (
                <div key={ex.id} className="p-4 bg-white rounded-2xl border border-gray-100 flex items-center gap-4 group">
                  <div className="w-10 h-10 rounded-xl bg-gray-50 flex items-center justify-center text-[#2E7300]">
                    {ex.type === 'IMAGE_SELECT' ? <ImageIcon size={18} /> : ex.type === 'SPEAK' ? <Mic size={18} /> : <Type size={18} />}
                  </div>
                  <div className="flex-1 min-w-0">
                    <p className="text-sm font-bold truncate">{ex.question}</p>
                    <p className="text-[10px] opacity-40 uppercase font-black">{ex.type}</p>
                  </div>
                  <div className="flex gap-1 opacity-0 group-hover:opacity-100 transition-opacity">
                    <button 
                      onClick={() => setEditingExercise(ex)}
                      className="p-2 hover:bg-gray-50 rounded-lg text-gray-400 hover:text-brand-primary"
                    >
                      <Edit3 size={14} />
                    </button>
                    <button 
                      onClick={() => handleDeleteExercise(ex.id)}
                      className="p-2 hover:bg-red-50 rounded-lg text-gray-400 hover:text-red-500"
                    >
                      <Trash2 size={14} />
                    </button>
                  </div>
                </div>
              ))}
            </div>
          </section>
        </div>
      )}

      {editingRange && (
        <ScoreRangeModal 
          range={editingRange.id ? editingRange : null}
          levels={levels}
          onClose={() => setEditingRange(null)}
          onSave={async (data) => {
            try {
              if (editingRange.id) {
                await api.put(`/learning/placement-tests/ranges/${editingRange.id}`, data);
                toast.success("Palier mis à jour");
              } else {
                await api.post(`/learning/placement-tests/${test.id}/ranges`, data);
                toast.success("Palier créé");
              }
              fetchTest();
            } catch (err) {
              toast.error("Erreur lors de l'enregistrement");
            }
          }}
        />
      )}

      {(isExerciseModalOpen || editingExercise) && (
        <ExerciseBuilderModal 
          testId={test.id}
          initialData={editingExercise}
          onClose={() => {
            setIsExerciseModalOpen(false);
            setEditingExercise(null);
          }}
          onSave={() => fetchTest()}
        />
      )}
    </div>
  );
}
