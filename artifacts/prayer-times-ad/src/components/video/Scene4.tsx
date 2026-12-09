import { motion } from 'framer-motion';

export function Scene4() {
  return (
    <motion.section className="scene" style={{ background: '#dfe4d8', color: '#173c32' }}
      initial={{ opacity: 0, clipPath: 'circle(12% at 50% 58%)' }}
      animate={{ opacity: 1, clipPath: 'circle(100% at 50% 58%)' }}
      exit={{ opacity: 0, scale: 0.92, clipPath: 'circle(22% at 50% 58%)' }}
      transition={{ duration: 0.68, ease: 'easeOut' }}>
      <div className="grain" style={{ opacity: 0.08 }} />
      <motion.div style={{ position: 'absolute', inset: '13% 18%', background: '#f8f6ed', boxShadow: '0 2.3vmin 7vmin rgba(25,61,48,.12)', padding: '2.2vmin' }}
        initial={{ scale: 0.94, rotate: -0.7, opacity: 0 }} animate={{ scale: 1, rotate: 0, opacity: 1 }}
        transition={{ delay: 0.26, duration: 0.58, ease: 'easeOut' }}>
        <div style={{ height: '100%', border: '1px solid #aa9568', outline: '1px solid rgba(170,149,104,.36)', outlineOffset: '-1.15vmin', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', position: 'relative' }}>
          <div style={{ position: 'absolute', top: '7%', left: '7%', color: '#aa9568', fontSize: '2vmin' }}>✧</div>
          <div style={{ position: 'absolute', top: '7%', right: '7%', color: '#aa9568', fontSize: '2vmin' }}>✧</div>
          <motion.div className="arabic-body" style={{ color: '#8e7955', fontSize: '2.2vmin', marginBottom: '2vmin' }}
            initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.76, duration: 0.4 }}>
            وَلِكُلِّ يَوْمٍ ذِكْر
          </motion.div>
          <motion.div className="arabic-display" style={{ color: '#183e33', textAlign: 'center', fontSize: '6vmin', lineHeight: 1.45, whiteSpace: 'nowrap' }}
            initial={{ opacity: 0, scale: 0.92 }} animate={{ opacity: 1, scale: 1 }} transition={{ delay: 1.02, duration: 0.58, ease: 'easeOut' }}>
            لحظةٌ هادئة…<br />وقلبٌ حاضر.
          </motion.div>
          <motion.div style={{ width: '14vmin', height: '1px', background: '#b29a67', marginTop: '2.4vmin', transformOrigin: 'center' }}
            initial={{ scaleX: 0 }} animate={{ scaleX: 1 }} transition={{ delay: 2.2, duration: 0.55 }} />
          <motion.div style={{ position: 'absolute', bottom: '-2vmin', left: 'calc(50% - 4vmin)', width: '8vmin', height: '8vmin', borderRadius: '50%', background: '#dfe4d8', border: '1px solid #aa9568', display: 'grid', placeItems: 'center' }}
            initial={{ scale: 0, rotate: -90 }} animate={{ scale: 1, rotate: 0 }} transition={{ delay: 3.08, type: 'spring', stiffness: 220, damping: 18 }}>
            <motion.div style={{ width: '3.1vmin', height: '3.1vmin', borderRadius: '50%', border: '1px solid #aa9568', boxShadow: '0 0 0 1vmin rgba(170,149,104,.12)' }}
              initial={{ scale: 0 }} animate={{ scale: 1 }} transition={{ delay: 3.26, duration: 0.3 }} />
          </motion.div>
        </div>
      </motion.div>
      <motion.div className="arabic-body" style={{ position: 'absolute', top: '7%', right: '8%', color: '#758276', fontSize: '1.8vmin', letterSpacing: '.1em' }}
        initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: 0.4, duration: 0.4 }}>
        مساحةٌ للحضور
      </motion.div>
      <motion.div style={{ position: 'absolute', inset: 0, background: '#173c32', zIndex: 3, transformOrigin: 'center' }}
        initial={{ scale: 0, borderRadius: '50%' }} animate={{ scale: [0, 0, 2.5], borderRadius: ['50%', '50%', '0%'] }}
        transition={{ delay: 3.66, duration: 0.35, ease: 'easeIn' }} />
    </motion.section>
  );
}
