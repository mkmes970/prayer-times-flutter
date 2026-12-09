import { motion } from 'framer-motion';

const times = [
  { name: 'الفجر', time: '—' },
  { name: 'الظهر', time: '—' },
  { name: 'العصر', time: '—' },
  { name: 'المغرب', time: '—' },
  { name: 'العشاء', time: '—' },
];

export function Scene2() {
  return (
    <motion.section className="scene" style={{ background: '#e8e7db', color: '#173c32' }}
      initial={{ opacity: 0, scale: 0.97 }} animate={{ opacity: 1, scale: 1 }}
      exit={{ opacity: 0, x: -34, scale: 0.94 }} transition={{ duration: 0.6, ease: 'easeOut' }}>
      <div className="grain" style={{ opacity: 0.08 }} />
      <motion.div style={{ position: 'absolute', left: '7%', top: '18%', width: '37%', direction: 'rtl' }}
        initial={{ opacity: 0, x: -24 }} animate={{ opacity: 1, x: 0 }}
        transition={{ delay: 0.44, duration: 0.55, ease: 'easeOut' }}>
        <span className="arabic-body" style={{ color: '#8e7955', fontSize: '2.1vmin', letterSpacing: '.05em' }}>كل شيءٍ في وقته</span>
        <h2 className="arabic-display" style={{ fontSize: '7.1vmin', lineHeight: 1.08, margin: '1.3vmin 0', color: '#163d32' }}>مواقيت<br />يومك</h2>
        <div style={{ width: '10vmin', height: '1px', background: '#b79b64', margin: '2vmin 0' }} />
        <p className="arabic-body" style={{ fontSize: '2.6vmin', color: '#65746a', lineHeight: 1.6, margin: 0 }}>اعرف موعد الصلاة القادمة<br />وتابع وقتها بوضوح.</p>
        <motion.div className="arabic-body" style={{ marginTop: '3.2vmin', fontSize: '2.15vmin', color: '#4c6156', whiteSpace: 'nowrap' }}
          initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: 1.82, duration: 0.35 }}>
          الفجر&nbsp; · &nbsp;الظهر&nbsp; · &nbsp;العصر&nbsp; · &nbsp;المغرب&nbsp; · &nbsp;العشاء
        </motion.div>
      </motion.div>
      <motion.div
        style={{ position: 'absolute', right: '8%', top: '13%', width: '44%', height: '74%', padding: '2.2vmin', borderRadius: '1.5vmin', background: '#f7f5ed', boxShadow: '0 2.6vmin 6vmin rgba(31,55,44,.16)', transformOrigin: 'center' }}
        initial={{ scale: 0.88, rotate: 1.2, opacity: 0 }} animate={{ scale: 1, rotate: 0, opacity: 1 }}
        transition={{ delay: 0.24, duration: 0.72, ease: 'easeOut' }}>
        <div className="filigree" style={{ height: '100%', padding: '3.5vmin 4vmin', position: 'relative', overflow: 'hidden', background: 'linear-gradient(135deg,#faf9f3,#f1f0e7)' }}>
          <div style={{ position: 'absolute', inset: '1.6vmin', border: '1px solid rgba(23,60,50,.16)', pointerEvents: 'none' }} />
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', color: '#a48d5d', fontSize: '1.75vmin', position: 'relative' }}>
            <span>مواقيت الصلاة</span><span style={{ letterSpacing: '.08em' }}>جدول اليوم</span>
          </div>
          <motion.div style={{ position: 'relative', textAlign: 'center', marginTop: '2.1vmin' }}
            initial={{ opacity: 0, scale: 0.88 }} animate={{ opacity: 1, scale: 1 }}
            transition={{ delay: 0.62, duration: 0.5, ease: 'easeOut' }}>
            <div style={{ color: '#a94335', fontFamily: 'var(--font-body)', fontSize: '8.5vmin', lineHeight: 1.05, fontWeight: 700, direction: 'ltr' }}>03:08:25</div>
            <div className="arabic-display" style={{ color: '#173c32', fontSize: '3.2vmin', marginTop: '.3vmin' }}>أذكار المساء</div>
          </motion.div>
          <motion.div style={{ position: 'relative', margin: '1.4vmin auto 1.1vmin', height: '1px', width: '76%', background: 'linear-gradient(90deg,transparent,#bfaa79,transparent)', transformOrigin: 'center' }}
            initial={{ scaleX: 0 }} animate={{ scaleX: 1 }} transition={{ delay: 0.88, duration: 0.46 }} />
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(5,1fr)', position: 'relative', textAlign: 'center', direction: 'rtl' }}>
            {times.map((item, i) => (
              <motion.div key={item.name} initial={{ opacity: 0, y: 12 }} animate={{ opacity: 1, y: 0 }}
                transition={{ delay: 1.06 + i * 0.11, duration: 0.35, ease: 'easeOut' }}>
                <div className="arabic-body" style={{ fontSize: '1.9vmin', color: i === 3 ? '#a17c40' : '#607267' }}>{item.name}</div>
                <div className="arabic-body" style={{ fontSize: '2vmin', color: '#244b3d', marginTop: '.25vmin' }}>{item.time}</div>
              </motion.div>
            ))}
          </div>
          <motion.div style={{ position: 'relative', marginTop: '1.5vmin', padding: '1.1vmin 2vmin', background: '#173c32', color: '#f4f0e4', display: 'flex', justifyContent: 'space-between', alignItems: 'center', borderRadius: '.7vmin' }}
            initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 1.62, duration: 0.4 }}>
            <span className="arabic-body" style={{ fontSize: '1.85vmin' }}>العدّ للصلاة القادمة</span>
            <span className="arabic-body" style={{ fontSize: '2.2vmin', color: '#e1c88f' }}>حسب منطقتك</span>
          </motion.div>
          <motion.div style={{ position: 'absolute', right: '17%', bottom: '12%', width: '1.4vmin', height: '1.4vmin', background: '#cfb77f', borderRadius: '50%', boxShadow: '0 0 3vmin #c9ad76' }}
            initial={{ scale: 0 }} animate={{ scale: [0, 1.5, 1], x: '-320%' }} transition={{ delay: 2.62, duration: 0.46 }} />
        </div>
      </motion.div>
      <motion.div style={{ position: 'absolute', left: '40%', top: '50%', width: '20vmin', height: '1px', background: '#c9ad76', transformOrigin: 'right' }}
        initial={{ scaleX: 0, opacity: 0 }} animate={{ scaleX: 1, opacity: 0.75 }} transition={{ delay: 2.92, duration: 0.5 }} />
    </motion.section>
  );
}
