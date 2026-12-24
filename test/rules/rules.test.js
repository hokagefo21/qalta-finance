// Проверка firestore.rules на локальном эмуляторе. Запуск: npm install && npm test
import { readFileSync } from 'node:fs';
import { after, before, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { collection, deleteDoc, doc, getDocs, setDoc } from 'firebase/firestore';

let env;
const operation = {
  type: 'expense', amount: 2500, accountId: 'card', toAccountId: null,
  category: 'cafe', date: new Date(), note: '', source: 'manual',
};
const operationOf = (db) => doc(db, 'users/alice/operations/1');

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-qalta',
    firestore: { rules: readFileSync('../../firestore.rules', 'utf8') },
  });
});
after(() => env.cleanup());

test('владелец создаёт, читает и удаляет операцию', async () => {
  const db = env.authenticatedContext('alice').firestore();
  await assertSucceeds(setDoc(operationOf(db), operation));
  await assertSucceeds(getDocs(collection(db, 'users/alice/operations')));
  await assertSucceeds(deleteDoc(operationOf(db)));
});

test('чужой пользователь и гость не видят данные', async () => {
  for (const context of [env.authenticatedContext('bob'), env.unauthenticatedContext()]) {
    const db = context.firestore();
    await assertFails(getDocs(collection(db, 'users/alice/operations')));
    await assertFails(setDoc(operationOf(db), operation));
  }
});

test('неверные операции отклоняются', async () => {
  const db = env.authenticatedContext('alice').firestore();
  for (const wrong of [
    { amount: 0 },
    { amount: 10.5 },
    { type: 'gift' },
    { type: 'transfer', toAccountId: 'card' },
    { note: 'x'.repeat(81) },
  ]) {
    await assertFails(setDoc(operationOf(db), { ...operation, ...wrong }));
  }
});

test('владелец создаёт счёт, остаток только целый', async () => {
  const db = env.authenticatedContext('alice').firestore();
  const account = { name: '', kind: 'cash', balance: -50, balanceAt: new Date() };
  await assertSucceeds(setDoc(doc(db, 'users/alice/accounts/1'), account));
  await assertFails(setDoc(doc(db, 'users/alice/accounts/2'), { ...account, balance: 1.5 }));
});
