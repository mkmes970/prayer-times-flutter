import { motion } from 'framer-motion';

export function Scene5() {
  return (
    <motion.section className="scene" style={{ background: 'radial-gradient(ellipse at center, #254c3e 0%, #173c32 56%, #102f28 100%)' }}
      initial={{ opacity: 1 }} animate={{ opacity: 1 }} exit={{ opacity: 0, scale: 1.08 }}
      transition={{ duration: 0.55, ease: 'easeOut' }}>
      <div className="grain" />
      <motion.div style={{ position: 'absolute', left: 'calc(50% - 17vmin)', top: 'calc(50% - 17vmin)', width: '34vmin', height: '34vmin', border: '1px solid rgba(211,187,130,.75)', borderRadius: '50%', display: 'grid', placeItems: 'center', boxShadow: '0 0 0 2.1vmin rgba(211,187,130,.055), 0 0 0 4.6vmin rgba(211,187,130,.03)' }}
        initial={{ scale: 0.5, rotate: -26, opacity: 0 }} animate={{ scale: 1, rotate: 0, opacity: 1 }}
        transition={{ delay: 0.24, duration: 0.72, ease: 'easeOut' }}>
        <motion.div style={{ width: '24vmin', height: '24vmin', border: '1px solid rgba(211,187,130,.55)', borderRadius: '50%', position: 'absolute' }}
          initial={{ scale: 0.7, rotate: 18 }} animate={{ scale: 1, rotate: 45 }} transition={{ delay: 0.32, duration: 0.8, ease: 'easeOut' }} />
        <motion.div style={{ width: '6vmin', height: '6vmin', borderRadius: '50%', background: '#d6bd82', boxShadow: '0 0 4vmin rgba(214,189,130,.35)' }}
          initial={{ scale: 0 }} animate={{ scale: [0, 1.2, 1] }} transition={{ delay: 0.66, duration: 0.5, ease: 'easeOut' }} />
      </motion.div>
      <motion.div style={{ position: 'absolute', top: 'calc(50% - 3.7vmin)', left: 0, right: 0, textAlign: 'center', color: '#faf6e9' }}
        initial={{ opacity: 0, y: 18 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.78, duration: 0.62, ease: 'easeOut' }}>
        <div className="arabic-display" style={{ fontSize: '7.4vmin', lineHeight: 1.2, textShadow: '0 1vmin 2vmin rgba(7,25,19,.18)' }}>مواقيت الصلاة</div>
        <motion.div style={{ margin: '2.1vmin auto 0', width: '33vmin', height: '1px', background: 'linear-gradient(90deg,transparent,#d7c18a,transparent)', transformOrigin: 'center' }}
          initial={{ scaleX: 0 }} animate={{ scaleX: 1 }} transition={{ delay: 1.42, duration: 0.6 }} />
        <motion.div className="arabic-body" style={{ marginTop: '1.8vmin', fontSize: '2.75vmin', color: '#d6ddce' }}
          initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: 1.72, duration: 0.45 }}>
          صلاتك في وقتها، وذكرك أقرب.
        </motion.div>
      </motion.div>
      <motion.div className="arabic-body" style={{ position: 'absolute', bottom: '11%', left: 0, right: 0, textAlign: 'center', color: '#c9ad76', fontSize: '2vmin' }}
        initial={{ opacity: 0, y: 8 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 2.45, duration: 0.4 }}>
        تطبيق مواقيت الصلاة
      </motion.div>
      <motion.div style={{ position: 'absolute', width: '70vmin', height: '70vmin', border: '1px solid rgba(220,198,145,.55)', borderRadius: '50%', left: 'calc(50% - 35vmin)', top: 'calc(50% - 35vmin)' }}
        initial={{ scale: 0.38, opacity: 0 }} animate={{ scale: 2.25, opacity: [0, 0.9, 0.65] }}
        transition={{ delay: 3.22, duration: 0.68, ease: 'easeIn' }} />
      <motion.div style={{ position: 'absolute', inset: 0, background: '#173c32', zIndex: 4, clipPath: 'circle(0% at 76% 50%)' }}
        animate={{ clipPath: ['circle(0% at 76% 50%)', 'circle(75% at 76% 50%)'] }}
        transition={{ delay: 3.76, duration: 0.22, ease: 'easeIn' }} />
    </motion.section>
  );
}
