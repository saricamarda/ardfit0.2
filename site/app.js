
(() => {
  'use strict';

  document.documentElement.classList.add('js');

  const $ = (selector, scope = document) => scope.querySelector(selector);
  const $$ = (selector, scope = document) => Array.from(scope.querySelectorAll(selector));
  const reduceMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  
  const header = $('#siteHeader');
  const toTop = $('#toTop');
  const navLinks = $$('.nav-link');
  const sections = $$('main section[id]');

  function onScroll() {
    const y = window.scrollY || window.pageYOffset;
    header.classList.toggle('scrolled', y > 12);
    toTop.classList.toggle('show', y > 620);

    let current = 'top';
    for (const section of sections) {
      if (section.getBoundingClientRect().top <= 150) current = section.id;
    }
    navLinks.forEach((link) => {
      link.classList.toggle('is-active', link.getAttribute('href') === '#' + current);
    });
  }

  window.addEventListener('scroll', onScroll, { passive: true });
  window.addEventListener('resize', onScroll);
  onScroll();

  toTop.addEventListener('click', () => {
    window.scrollTo({ top: 0, behavior: reduceMotion ? 'auto' : 'smooth' });
  });

  
  const navToggle = $('#navToggle');
  const nav = $('#mainNav');

  function closeNav() {
    nav.classList.remove('open');
    navToggle.setAttribute('aria-expanded', 'false');
    navToggle.setAttribute('aria-label', 'Menüyü aç');
  }

  navToggle.addEventListener('click', () => {
    const isOpen = nav.classList.toggle('open');
    navToggle.setAttribute('aria-expanded', String(isOpen));
    navToggle.setAttribute('aria-label', isOpen ? 'Menüyü kapat' : 'Menüyü aç');
  });

  $$('a', nav).forEach((link) => link.addEventListener('click', closeNav));

  document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape') closeNav();
  });

  window.addEventListener('resize', () => {
    if (window.innerWidth > 980) closeNav();
  });

  
  const revealEls = $$('.reveal');

  if (reduceMotion || !('IntersectionObserver' in window)) {
    revealEls.forEach((el) => el.classList.add('in'));
  } else {
    const revealObserver = new IntersectionObserver((entries, observer) => {
      entries.forEach((entry) => {
        if (!entry.isIntersecting) return;
        const el = entry.target;
        const siblings = Array.from(el.parentElement.children).filter((c) => c.classList.contains('reveal'));
        const index = Math.max(0, siblings.indexOf(el)) % 4;
        el.style.transitionDelay = (index * 70) + 'ms';
        el.classList.add('in');
        observer.unobserve(el);
        window.setTimeout(() => { el.style.transitionDelay = ''; }, 950);
      });
    }, { threshold: 0.12, rootMargin: '0px 0px -40px 0px' });
    revealEls.forEach((el) => revealObserver.observe(el));
  }

  
  const counters = $$('[data-count]');
  const trFormat = new Intl.NumberFormat('tr-TR');

  function runCounter(el) {
    const target = Number(el.dataset.count);
    const suffix = el.dataset.suffix || '';
    if (!Number.isFinite(target)) return;

    if (reduceMotion) {
      el.textContent = trFormat.format(target) + suffix;
      return;
    }

    const duration = 1400;
    const start = performance.now();
    el.textContent = '0' + suffix;

    function tick(now) {
      const progress = Math.min(1, (now - start) / duration);
      const eased = 1 - Math.pow(1 - progress, 3);
      el.textContent = trFormat.format(Math.round(target * eased)) + suffix;
      if (progress < 1) window.requestAnimationFrame(tick);
    }
    window.requestAnimationFrame(tick);
  }

  if (!('IntersectionObserver' in window)) {
    counters.forEach((el) => { el.textContent = trFormat.format(Number(el.dataset.count)) + (el.dataset.suffix || ''); });
  } else {
    const counterObserver = new IntersectionObserver((entries, observer) => {
      entries.forEach((entry) => {
        if (!entry.isIntersecting) return;
        runCounter(entry.target);
        observer.unobserve(entry.target);
      });
    }, { threshold: 0.5 });
    counters.forEach((el) => counterObserver.observe(el));
  }

  
  const filterButtons = $$('.filter');
  const classCards = $$('.class-card');
  const classesEmpty = $('#classesEmpty');

  filterButtons.forEach((button) => {
    button.addEventListener('click', () => {
      const filter = button.dataset.filter;

      filterButtons.forEach((b) => {
        const active = b === button;
        b.classList.toggle('is-active', active);
        b.setAttribute('aria-selected', String(active));
      });

      let visibleCount = 0;
      classCards.forEach((card) => {
        const show = filter === 'all' || card.dataset.cat === filter;
        card.hidden = !show;
        if (show) visibleCount += 1;
      });

      if (classesEmpty) classesEmpty.hidden = visibleCount > 0;
    });
  });

  
  const billingButtons = $$('.billing-toggle button');

  billingButtons.forEach((button) => {
    button.addEventListener('click', () => {
      const mode = button.dataset.billing === 'monthly' ? 'monthly' : 'total';

      billingButtons.forEach((b) => {
        const active = b === button;
        b.classList.toggle('is-active', active);
        b.setAttribute('aria-pressed', String(active));
      });

      $$('.plan-price').forEach((price) => {
        const amount = $('.amount', price);
        const period = $('.period', price);
        if (!amount || !period) return;
        amount.textContent = mode === 'monthly' ? amount.dataset.monthly : amount.dataset.total;
        period.textContent = mode === 'monthly' ? period.dataset.periodMonthly : period.dataset.periodTotal;
      });
    });
  });

  
  const form = $('#contactForm');
  const interestSelect = $('#interest');
  const successBox = $('#formSuccess');

  function scrollToFormAndFocus() {
    const target = $('#iletisim');
    if (target) target.scrollIntoView({ behavior: reduceMotion ? 'auto' : 'smooth', block: 'start' });
    const focusDelay = reduceMotion ? 0 : 650;
    window.setTimeout(() => {
      const firstEmpty = ['fullName', 'phone', 'email'].map((n) => form.elements[n]).find((el) => !el.value.trim());
      (firstEmpty || form.elements.fullName).focus({ preventScroll: true });
    }, focusDelay);
  }

  function prefillInterest(value) {
    if (!interestSelect || !value) return;
    const exists = Array.from(interestSelect.options).some((opt) => opt.value === value);
    if (!exists) return;
    interestSelect.value = value;
    const field = interestSelect.closest('.field');
    if (field) field.classList.remove('invalid');
    if (successBox) successBox.hidden = true;
  }

  $$('.js-join').forEach((button) => {
    button.addEventListener('click', () => {
      prefillInterest(button.dataset.class);
      scrollToFormAndFocus();
    });
  });

  $$('.js-plan').forEach((button) => {
    button.addEventListener('click', () => {
      prefillInterest(button.dataset.plan);
      scrollToFormAndFocus();
    });
  });

  
  if (form) {
    const rules = {
      fullName: (value) => {
        const v = value.trim();
        if (v.length < 3) return 'Lütfen ad ve soyadını yaz.';
        if (!/\s/.test(v)) return 'Ad ve soyadını birlikte yaz.';
        return '';
      },
      phone: (value) => {
        const digits = value.replace(/\D/g, '');
        if (!value.trim()) return 'Telefon numaranı yaz.';
        if (digits.length < 10 || digits.length > 13) return 'Geçerli bir telefon numarası gir (10–13 hane).';
        return '';
      },
      email: (value) => {
        if (!value.trim()) return 'E-posta adresini yaz.';
        if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(value.trim())) return 'Geçerli bir e-posta adresi gir.';
        return '';
      },
      interest: (value) => (value ? '' : 'Bir plan veya ders seç.')
    };

    function setFieldState(name, message) {
      const input = form.elements[name];
      if (!input) return;
      const field = input.closest('.field');
      const error = $(`[data-error-for="${name}"]`, form);
      if (field) field.classList.toggle('invalid', Boolean(message));
      if (error) error.textContent = message;
      input.setAttribute('aria-invalid', message ? 'true' : 'false');
    }

    function validateField(name) {
      const input = form.elements[name];
      if (!input || !rules[name]) return true;
      const message = rules[name](input.value);
      setFieldState(name, message);
      return !message;
    }

    Object.keys(rules).forEach((name) => {
      const input = form.elements[name];
      if (!input) return;
      input.addEventListener('blur', () => validateField(name));
      input.addEventListener('input', () => {
        const field = input.closest('.field');
        if (field && field.classList.contains('invalid')) validateField(name);
      });
      input.addEventListener('change', () => {
        const field = input.closest('.field');
        if (field && field.classList.contains('invalid')) validateField(name);
      });
    });

    form.addEventListener('submit', (event) => {
      event.preventDefault();

      let valid = true;
      let firstInvalid = null;

      Object.keys(rules).forEach((name) => {
        const ok = validateField(name);
        if (!ok) {
          valid = false;
          if (!firstInvalid) firstInvalid = form.elements[name];
        }
      });

      if (!valid) {
        if (successBox) successBox.hidden = true;
        if (firstInvalid) firstInvalid.focus();
        return;
      }

      const fullName = form.elements.fullName.value.trim();
      const interest = form.elements.interest.value;
      const firstName = fullName.split(/\s+/)[0];

      const successText = $('#formSuccessText');
      if (successText) {
        successText.textContent =
          `${firstName}, "${interest}" tercihinle talebini aldık. Kayıt ekibimiz en kısa sürede seninle iletişime geçecek.`;
      }
      if (successBox) {
        successBox.hidden = false;
        successBox.scrollIntoView({ behavior: reduceMotion ? 'auto' : 'smooth', block: 'nearest' });
      }

      form.reset();
      Object.keys(rules).forEach((name) => setFieldState(name, ''));
    });
  }
})();
