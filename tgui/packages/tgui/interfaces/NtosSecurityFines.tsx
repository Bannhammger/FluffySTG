import { useState } from 'react';
import {
  BlockQuote,
  Button,
  Input,
  LabeledList,
  NoticeBox,
  RestrictedInput,
  Section,
  Stack,
  Table,
  TextArea,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { NtosWindow } from '../layouts';

type Fine = {
  ref: string;
  name: string;
  details: string;
  author: string;
  time: string;
  amount: number;
};

type Data = {
  fines: Fine[];
  has_id: boolean;
  owner_name: string;
  balance: number | null;
  max_fine: number;
  can_issue: boolean;
  selected_target: {
    ref: string;
    name: string;
  } | null;
};

export const NtosSecurityFines = () => {
  const { data } = useBackend<Data>();

  return (
    <NtosWindow width={460} height={600}>
      <NtosWindow.Content scrollable>
        <Stack fill vertical>
          {data.can_issue && (
            <Stack.Item>
              <IssueFine />
            </Stack.Item>
          )}
          <Stack.Item grow>
            <FineList />
          </Stack.Item>
        </Stack>
      </NtosWindow.Content>
    </NtosWindow>
  );
};

const IssueFine = () => {
  const { act, data } = useBackend<Data>();
  const [name, setName] = useState('');
  const [details, setDetails] = useState('');
  const [amount, setAmount] = useState(1);
  const [amountIsValid, setAmountIsValid] = useState(true);

  const submit = () => {
    if (!data.selected_target || !name.trim() || !amountIsValid) return;
    act('issue_fine', {
      crew_ref: data.selected_target.ref,
      name,
      details,
      amount,
    });
    setName('');
    setDetails('');
    setAmount(1);
  };

  return (
    <Section title="Issue fine">
      {data.selected_target ? (
        <Stack vertical>
          <Stack.Item>
            <LabeledList>
              <LabeledList.Item label="Crew member">
                {data.selected_target.name}
              </LabeledList.Item>
            </LabeledList>
          </Stack.Item>
          <Stack.Item>
            <Input
              fluid
              maxLength={24}
              onChange={setName}
              placeholder="Article"
              value={name}
            />
          </Stack.Item>
          <Stack.Item>
            <TextArea
              fluid
              height={3}
              maxLength={1024}
              onChange={setDetails}
              placeholder="Officer's note"
              value={details}
            />
          </Stack.Item>
          <Stack.Item>
            <RestrictedInput
              fluid
              maxValue={data.max_fine}
              minValue={1}
              onChange={setAmount}
              onValidationChange={setAmountIsValid}
              value={amount}
            />
          </Stack.Item>
          <Stack.Item>
            <Button
              disabled={!name.trim() || !amountIsValid}
              icon="print"
              onClick={submit}
            >
              Submit fine
            </Button>
          </Stack.Item>
        </Stack>
      ) : (
        <NoticeBox>
          Right-click a crew member with this PDA to select them.
        </NoticeBox>
      )}
    </Section>
  );
};

const FineList = () => {
  const { act, data } = useBackend<Data>();
  const { fines = [] } = data;

  if (!data.has_id) {
    return (
      <Section title="Outstanding fines">
        <NoticeBox>Insert your ID card to view and pay your fines.</NoticeBox>
      </Section>
    );
  }

  return (
    <Section
      fill
      scrollable
      title={
        data.owner_name
          ? `Outstanding fines for ${data.owner_name}`
          : 'Outstanding fines'
      }
    >
      <NoticeBox>Account balance: {data.balance || 0} credits</NoticeBox>
      {!fines.length ? (
        <NoticeBox>No outstanding fines.</NoticeBox>
      ) : (
        <Stack vertical>
          {fines.map((fine) => (
            <Stack.Item key={fine.ref}>
              <Section title={fine.name}>
                <Table>
                  <Table.Row>
                    <Table.Cell>Amount</Table.Cell>
                    <Table.Cell collapsing>
                      {fine.amount} credits
                    </Table.Cell>
                  </Table.Row>
                  <Table.Row>
                    <Table.Cell>Issued by</Table.Cell>
                    <Table.Cell collapsing>{fine.author}</Table.Cell>
                  </Table.Row>
                  <Table.Row>
                    <Table.Cell>Issued</Table.Cell>
                    <Table.Cell collapsing>{fine.time}</Table.Cell>
                  </Table.Row>
                </Table>
                {!!fine.details && (
                  <Section title="Officer's note">
                    <BlockQuote>{fine.details}</BlockQuote>
                  </Section>
                )}
                <Button
                  disabled={(data.balance || 0) < fine.amount}
                  icon="coins"
                  onClick={() => act('pay_fine', { fine_ref: fine.ref })}
                >
                  Pay fine
                </Button>
              </Section>
            </Stack.Item>
          ))}
        </Stack>
      )}
    </Section>
  );
};
