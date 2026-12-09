import { motion } from 'framer-motion';

const stops = [
  { name: 'الفجر', x: '10%' },
  { name: 'الظهر', x: '30%' },
  { name: 'العصر', x: '50%' },
  { name: 'المغرب', x: '70%' },
  { name: 'العشاء', x: '90%' },
];

export function Scene3() {
  return (
    <motion.section className="scene" style={{ background: '#183e33' }}
      initial={{ opacity: 0, scale: 1.04 }} animate={{ opacity: 1, scale: 1 }}
      exit={{ opacity: 0, scale: 1.12, y: -20 }} transition={{ duration: 0.55, ease: 'easeOut' }}>
      <div className="grain" style={{ opacity: 0.11 }} />
      <motion.div style={{ position: 'absolute', right: '7%', top: '13%', color: '#d3bd8a', fontSize: '2.2vmin' }}
        initial={{ opacity: 0, y: -8 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.3, duration: 0.4 }}>
        إيقاعُ اليوم
      </motion.div>
      <motion.h2 className="arabic-display" style={{ position: 'absolute', right: '7%', top: '18%', margin: 0, color: '#f5f1e4', fontSize: '6.6vmin', lineHeight: 1.15 }}
        initial={{ opacity: 0, x: 22 }} animate={{ opacity: 1, x: 0 }} transition={{ delay: 0.45, duration: 0.5 }}>
        من الفجر إلى العشاء
      </motion.h2>
      <div style={{ position: 'absolute', left: '7%', right: '7%', top: '58%', height: '1px', background: 'rgba(213,194,143,.25)' }} />
      <motion.div style={{ position: 'absolute', left: '7%', right: '7%', top: '58%', height: '2px', background: 'linear-gradient(90deg,transparent,#d1b77e,transparent)', transformOrigin: 'right' }}
        initial={{ scaleX: 0 }} animate={{ scaleX: 1 }} transition={{ delay: 0.42, duration: 2.35, ease: 'linear' }} />
      {stops.map((stop, i) => (
        <motion.div key={stop.name} style={{ position: 'absolute', top: '58%', left: stop.x, width: '2.4vmin', height: '2.4vmin', marginTop: '-1.2vmin', border: '1px solid #d4bd86', borderRadius: '50%', background: '#183e33', display: 'grid', placeItems: 'center' }}
          initial={{ scale: 0, opacity: 0 }} animate={{ scale: 1, opacity: 1 }} transition={{ delay: 0.53 + i * 0.54, type: 'spring', stiffness: 260, damping: 18 }}>
          <motion.div style={{ width: '.7vmin', height: '.7vmin', borderRadius: '50%', background: '#dbc58f' }}
            initial={{ scale: 0 }} animate={{ scale: 1 }} transition={{ delay: 0.64 + i * 0.54, duration: 0.2 }} />
          <motion.div className="arabic-body" style={{ position: 'absolute', top: '4vmin', whiteSpace: 'nowrap', color: i === 3 ? '#e4c982' : '#d0d6c7', fontSize: '2.25vmin' }}
            initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.68 + i * 0.54, duration: 0.35 }}>
            {stop.name}
          </motion.div>
        </motion.div>
      ))}
      <motion.div style={{ position: 'absolute', left: '7%', top: '35%', width: '3.2vmin', height: '3.2vmin', background: '#dec58b', borderRadius: '50%', boxShadow: '0 0 5vmin rgba(222,197,139,.8)' }}
        initial={{ x: 0, scale: 0.65, opacity: 0.2 }} animate={{ x: 'calc(81vw)', scale: [0.65, 1.3, 0.9], opacity: [0.2, 1, 0.82] }}
        transition={{ delay: 0.52, duration: 2.8, ease: 'easeInOut' }} />
      <motion.div style={{ position: 'absolute', left: 'calc(50% - 3.5vmin)', top: 'calc(58% - 3.5vmin)', width: '7vmin', height: '7vmin', border: '1px solid rgba(222,197,139,.75)', borderRadius: '50%', background: '#d4bd86', boxShadow: '0 0 6vmin rgba(222,197,139,.2)' }}
        initial={{ scale: 0, opacity: 0 }} animate={{ scale: [0, 1, 1.5], opacity: [0, 1, 0.9] }} transition={{ delay: 3.18, duration: 0.72, ease: 'easeOut' }} />
      <motion.div style={{ position: 'absolute', bottom: '12%', right: '7%', color: 'rgba(224,211,171,.6)', fontSize: '1.75vmin', letterSpacing: '.07em' }}
        initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: 1.1, duration: 0.4 }}>
        مواعيدٌ واضحة · يومٌ أكثرُ حضوراً
      </motion.div>
    </motion.section>
  );
}
